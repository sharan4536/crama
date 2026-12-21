import {ApiError, identifier} from './domain.js';
import {fingerprint} from './finance.js';
import {
  retailCollections,
  skuInput,
  initialStockInput,
  stockAdjustInput,
  saleInput,
  computeSaleTotals,
  returnInput,
} from './retail-domain.js';

const row = d => ({id: d.id, ...d.data()});
const stamp = () => new Date().toISOString();

export async function handleRetail({request, response, workspace, path, body, db, uid, role, changed, audit}) {
  const entity = path[2], id = path[3], method = request.method;
  if (!retailCollections.includes(entity)) return false;

  if (entity === 'retail_skus') {
    if (!['owner', 'manager'].includes(role)) {
      throw new ApiError(403, 'Only owners and managers can manage retail SKUs.');
    }
    if (method === 'PUT' && path.length === 4) {
      const skuId = identifier(id);
      const value = skuInput(body);
      const openingStock = initialStockInput(body);
      const result = await db.runTransaction(async tx => {
        const ref = workspace.collection('retail_skus').doc(skuId);
        const [studio, old, dupCheck] = await Promise.all([
          tx.get(workspace),
          tx.get(ref),
          tx.get(workspace.collection('retail_skus').where('skuCode', '==', value.skuCode)),
        ]);
        const conflict = dupCheck.docs.find(d => d.id !== skuId && d.data().archived !== true);
        if (conflict && !value.archived) {
          throw new ApiError(409, `SKU code ${value.skuCode} is already assigned to another active product.`);
        }
        if (value.archived && old.exists && (old.data().stockQty ?? 0) > 0) {
          throw new ApiError(409, 'Clear or adjust remaining stock to zero before archiving this SKU.');
        }
        const revision = (studio.data().collectionRevisions?.retail_skus ?? 0) + 1;
        const currentCurrency = studio.data().currency ?? 'USD';
        const stockQty = old.exists ? (old.data().stockQty ?? 0) : openingStock;
        const record = {
          ...value,
          stockQty,
          currency: old.data()?.currency ?? currentCurrency,
          _revision: revision,
          createdAt: old.data()?.createdAt ?? stamp(),
          updatedAt: stamp(),
        };
        tx.set(ref, record);
        changed(tx, workspace, 'retail_skus');
        audit(tx, workspace, uid, 'retail_sku.saved', ref.id);
        return {id: ref.id, ...record};
      });
      response.json(result);
      return true;
    }

    if (method === 'POST' && path.length === 5 && path[4] === 'adjust') {
      const skuId = identifier(id);
      const value = stockAdjustInput(body);
      const hash = fingerprint({skuId, delta: value.delta, reason: value.reason});
      const result = await db.runTransaction(async tx => {
        const ref = workspace.collection('retail_skus').doc(skuId);
        const adjRef = ref.collection('adjustments').doc(value.requestId);
        const [studio, old, previous] = await Promise.all([tx.get(workspace), tx.get(ref), tx.get(adjRef)]);
        if (!old.exists) throw new ApiError(404, 'Retail SKU not found.');
        if (previous.exists) {
          if (previous.data().fingerprint !== hash) throw new ApiError(409, 'This adjustment reference was already used.');
          return row(old);
        }
        if (old.data().archived) throw new ApiError(409, 'Restore this SKU before adjusting stock.');
        const nextQty = (old.data().stockQty ?? 0) + value.delta;
        if (nextQty < 0) throw new ApiError(409, 'Insufficient stock on hand for this adjustment.');
        const revision = (studio.data().collectionRevisions?.retail_skus ?? 0) + 1;
        tx.update(ref, {stockQty: nextQty, _revision: revision, updatedAt: stamp()});
        tx.create(adjRef, {...value, stockBefore: old.data().stockQty ?? 0, stockAfter: nextQty, fingerprint: hash, createdAt: stamp(), recordedBy: uid});
        changed(tx, workspace, 'retail_skus');
        audit(tx, workspace, uid, 'retail_sku.adjusted', ref.id);
        return {...row(old), stockQty: nextQty, _revision: revision};
      });
      response.json(result);
      return true;
    }
  }

  if (entity === 'retail_sales' && method === 'POST' && path.length === 3) {
    const value = saleInput(body);
    const hash = fingerprint({customerId: value.customerId, items: value.items, discountCents: value.discountCents, paymentMethod: value.paymentMethod, notes: value.notes});
    const result = await db.runTransaction(async tx => {
      const ref = workspace.collection('retail_sales').doc(value.requestId);
      const [studio, existing, customerSnap, ...skuSnaps] = await Promise.all([
        tx.get(workspace),
        tx.get(ref),
        value.customerId ? tx.get(workspace.collection('customers').doc(value.customerId)) : Promise.resolve(null),
        ...value.items.map(item => tx.get(workspace.collection('retail_skus').doc(item.skuId))),
      ]);
      if (existing.exists) {
        if (existing.data().fingerprint !== hash) throw new ApiError(409, 'This sale reference was already used.');
        return row(existing);
      }
      if (value.customerId && (!customerSnap || !customerSnap.exists)) {
        throw new ApiError(400, 'Selected customer was not found.');
      }
      const settings = studio.data().financeSettings ?? {taxMode: 'none', taxBps: 0, taxLabel: 'Tax'};
      const currentCurrency = studio.data().currency ?? 'USD';
      const skuRevision = (studio.data().collectionRevisions?.retail_skus ?? 0) + 1;
      const saleRevision = (studio.data().collectionRevisions?.retail_sales ?? 0) + 1;

      const pricedItems = [];
      const stockUpdates = [];
      for (let i = 0; i < value.items.length; i++) {
        const line = value.items[i];
        const snap = skuSnaps[i];
        if (!snap.exists || snap.data().archived) {
          throw new ApiError(400, 'One of the selected items is unavailable.');
        }
        const sku = snap.data();
        if (sku.currency && sku.currency !== currentCurrency) {
          throw new ApiError(409, `${sku.name} is priced in ${sku.currency}; studio currency is ${currentCurrency}.`);
        }
        if ((sku.stockQty ?? 0) < line.qty) {
          throw new ApiError(409, `Only ${sku.stockQty ?? 0} in stock for ${sku.name} (${sku.size}).`);
        }
        pricedItems.push({
          skuId: snap.id,
          skuCode: sku.skuCode,
          name: sku.name,
          size: sku.size,
          color: sku.color,
          qty: line.qty,
          unitPriceCents: sku.priceCents,
          lineTotalCents: sku.priceCents * line.qty,
        });
        stockUpdates.push({ref: snap.ref, nextQty: (sku.stockQty ?? 0) - line.qty});
      }

      const taxBps = settings.taxMode === 'inclusive' ? (settings.taxBps ?? 0) : 0;
      const totals = computeSaleTotals(pricedItems, value.discountCents, taxBps);
      const nextSaleNumber = studio.data().nextSaleNumber ?? 1;
      const receiptNumber = `POS-${String(nextSaleNumber).padStart(5, '0')}`;
      const profile = studio.data().profile ?? {legalName: studio.data().name};
      const record = {
        receiptNumber,
        customerId: value.customerId,
        customerName: customerSnap ? customerSnap.data().name : 'Walk-in customer',
        items: pricedItems,
        currency: currentCurrency,
        ...totals,
        taxBps,
        taxLabel: settings.taxLabel ?? 'Tax',
        taxMode: settings.taxMode ?? 'none',
        paymentMethod: value.paymentMethod,
        paidCents: totals.totalCents,
        returnedCents: 0,
        returnedQtyBySku: {},
        seller: profile,
        status: 'completed',
        notes: value.notes,
        _revision: saleRevision,
        createdAt: stamp(),
        createdBy: uid,
        fingerprint: hash,
      };
      for (const u of stockUpdates) {
        tx.update(u.ref, {stockQty: u.nextQty, _revision: skuRevision, updatedAt: stamp()});
      }
      tx.create(ref, record);
      changed(tx, workspace, ['retail_skus', 'retail_sales'], {nextSaleNumber: nextSaleNumber + 1});
      audit(tx, workspace, uid, 'retail_sale.completed', ref.id);
      return {id: ref.id, ...record};
    });
    response.status(201).json(result);
    return true;
  }

  if (entity === 'retail_returns' && method === 'POST' && path.length === 3) {
    const value = returnInput(body);
    const hash = fingerprint({
      saleId: value.saleId,
      kind: value.kind,
      returnedItems: value.returnedItems,
      replacementItems: value.replacementItems,
      paymentMethod: value.paymentMethod,
      reason: value.reason,
    });
    const allSkuIds = [...new Set([...value.returnedItems.map(i => i.skuId), ...value.replacementItems.map(i => i.skuId)])];
    const result = await db.runTransaction(async tx => {
      const ref = workspace.collection('retail_returns').doc(value.requestId);
      const saleRef = workspace.collection('retail_sales').doc(value.saleId);
      const [studio, existing, saleSnap, ...skuSnaps] = await Promise.all([
        tx.get(workspace),
        tx.get(ref),
        tx.get(saleRef),
        ...allSkuIds.map(sid => tx.get(workspace.collection('retail_skus').doc(sid))),
      ]);
      if (existing.exists) {
        if (existing.data().fingerprint !== hash) throw new ApiError(409, 'This return reference was already used.');
        return row(existing);
      }
      if (!saleSnap.exists) throw new ApiError(404, 'Original sale receipt was not found.');
      const sale = saleSnap.data();
      const skuMap = new Map(skuSnaps.filter(s => s.exists).map(s => [s.id, s]));
      const stockDelta = new Map();
      const returnedQtyBySku = {...(sale.returnedQtyBySku ?? {})};

      // Calculate exact prorated return value respecting any original sale discount.
      const grossTotal = sale.grossCents ?? sale.items.reduce((n, it) => n + it.lineTotalCents, 0);
      const returnedDetails = [];
      let returnedGross = 0;
      for (const item of value.returnedItems) {
        const soldLine = sale.items.find(it => it.skuId === item.skuId);
        if (!soldLine) throw new ApiError(400, 'Returned item was not part of this sale.');
        const alreadyReturned = returnedQtyBySku[item.skuId] ?? 0;
        if (alreadyReturned + item.qty > soldLine.qty) {
          throw new ApiError(409, `Cannot return ${item.qty} × ${soldLine.name}; only ${soldLine.qty - alreadyReturned} remaining.`);
        }
        returnedQtyBySku[item.skuId] = alreadyReturned + item.qty;
        const lineGross = soldLine.unitPriceCents * item.qty;
        returnedGross += lineGross;
        returnedDetails.push({
          skuId: soldLine.skuId,
          skuCode: soldLine.skuCode,
          name: soldLine.name,
          size: soldLine.size,
          color: soldLine.color,
          qty: item.qty,
          unitPriceCents: soldLine.unitPriceCents,
          lineTotalCents: lineGross,
          restock: item.restock,
        });
        if (item.restock) {
          stockDelta.set(item.skuId, (stockDelta.get(item.skuId) ?? 0) + item.qty);
        }
      }

      const remainingReturnable = sale.totalCents - (sale.returnedCents ?? 0);
      const allNowReturned = sale.items.every(it => (returnedQtyBySku[it.skuId] ?? 0) >= it.qty);
      const returnedTotalCents = allNowReturned
        ? remainingReturnable
        : Math.min(remainingReturnable, Math.round((returnedGross * sale.totalCents) / grossTotal));

      const replacementDetails = [];
      let replacementTotalCents = 0;
      for (const item of value.replacementItems) {
        const snap = skuMap.get(item.skuId);
        if (!snap || snap.data().archived) throw new ApiError(400, 'Selected replacement SKU is unavailable.');
        const sku = snap.data();
        if (sku.currency && sku.currency !== sale.currency) {
          throw new ApiError(409, `${sku.name} currency (${sku.currency}) does not match sale currency (${sale.currency}).`);
        }
        const lineTotal = sku.priceCents * item.qty;
        replacementTotalCents += lineTotal;
        replacementDetails.push({
          skuId: snap.id,
          skuCode: sku.skuCode,
          name: sku.name,
          size: sku.size,
          color: sku.color,
          qty: item.qty,
          unitPriceCents: sku.priceCents,
          lineTotalCents: lineTotal,
        });
        stockDelta.set(item.skuId, (stockDelta.get(item.skuId) ?? 0) - item.qty);
      }

      const skuRevision = (studio.data().collectionRevisions?.retail_skus ?? 0) + 1;
      const saleRevision = (studio.data().collectionRevisions?.retail_sales ?? 0) + 1;
      const returnRevision = (studio.data().collectionRevisions?.retail_returns ?? 0) + 1;

      for (const [sid, delta] of stockDelta.entries()) {
        if (delta === 0) continue;
        const snap = skuMap.get(sid);
        if (!snap) throw new ApiError(404, 'SKU record not found for stock update.');
        const nextQty = (snap.data().stockQty ?? 0) + delta;
        if (nextQty < 0) {
          throw new ApiError(409, `Only ${snap.data().stockQty ?? 0} in stock for ${snap.data().name} (${snap.data().size}).`);
        }
        tx.update(snap.ref, {stockQty: nextQty, _revision: skuRevision, updatedAt: stamp()});
      }

      const nextReturnedCents = (sale.returnedCents ?? 0) + returnedTotalCents;
      const nextStatus = allNowReturned ? 'returned' : 'partially_returned';
      tx.update(saleRef, {
        returnedCents: nextReturnedCents,
        returnedQtyBySku,
        status: nextStatus,
        _revision: saleRevision,
      });

      const netDeltaCents = replacementTotalCents - returnedTotalCents;
      const record = {
        saleId: saleSnap.id,
        receiptNumber: sale.receiptNumber,
        kind: value.kind,
        returnedItems: returnedDetails,
        replacementItems: replacementDetails,
        returnedTotalCents,
        replacementTotalCents,
        netDeltaCents,
        paymentMethod: value.paymentMethod,
        reason: value.reason,
        currency: sale.currency,
        seller: sale.seller,
        _revision: returnRevision,
        createdAt: stamp(),
        createdBy: uid,
        fingerprint: hash,
      };
      tx.create(ref, record);
      changed(tx, workspace, ['retail_skus', 'retail_sales', 'retail_returns']);
      audit(tx, workspace, uid, `retail_${value.kind}.recorded`, ref.id);
      return {id: ref.id, ...record};
    });
    response.status(201).json(result);
    return true;
  }

  throw new ApiError(404, 'Endpoint not found.');
}
