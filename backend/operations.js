import {ApiError, identifier, text, money} from './domain.js';

export const operationCollections = ['materials', 'suppliers'];
const roles = ['owner', 'manager'];
export function quantity(value, {positive = false} = {}) {
  if (!Number.isSafeInteger(value) || value < (positive ? 1 : 0) || value > 1000000000) throw new ApiError(400, 'Enter a valid quantity with at most three decimal places.');
  return value;
}
export function supplierInput(body) {
  const email = text(body.email ?? '', 'Email', {required: false, max: 254});
  if (email && !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)) throw new ApiError(400, 'Enter a valid email.');
  return {name: text(body.name, 'Supplier name', {max: 120}), phone: text(body.phone ?? '', 'Phone', {required: false, max: 40}), email, notes: text(body.notes ?? '', 'Notes', {required: false, max: 2000}), archived: body.archived === true};
}
export function materialInput(body) {
  if (!['m', 'yd', 'pcs', 'kg'].includes(body.unit)) throw new ApiError(400, 'Choose a supported material unit.');
  return {name: text(body.name, 'Material name', {max: 120}), sku: text(body.sku ?? '', 'Reference', {required: false, max: 80}), unit: body.unit, minimumMilli: quantity(body.minimumMilli ?? 0), costCents: money(body.costCents ?? 0), supplierId: body.supplierId == null ? null : identifier(body.supplierId), archived: body.archived === true};
}
export function stockResult(material, reservedForOrder, body) {
  const amount = quantity(body.quantityMilli, {positive: true});
  let onHand = material.quantityMilli, reserved = material.reservedMilli, allocation = reservedForOrder;
  switch (body.kind) {
    case 'receive': onHand += amount; break;
    case 'use': onHand -= amount; break;
    case 'reserve': reserved += amount; allocation += amount; break;
    case 'release': reserved -= amount; allocation -= amount; break;
    case 'useReserved': onHand -= amount; reserved -= amount; allocation -= amount; break;
    default: throw new ApiError(400, 'Choose a stock movement.');
  }
  if (allocation < 0) throw new ApiError(409, 'This order does not have enough reserved material.');
  if (onHand < 0 || reserved < 0 || reserved > onHand) throw new ApiError(409, 'There is not enough available stock.');
  quantity(onHand); quantity(reserved);
  return {quantityMilli: onHand, reservedMilli: reserved, allocationMilli: allocation};
}

export async function handleOperations({request, response, workspace, path, body, db, uid, role, changed, audit}) {
  const entity = path[2], id = path[3];
  if (!['materials', 'suppliers', 'profile'].includes(entity)) return false;
  if (entity === 'materials' && path.length === 5 && path[4] === 'reservations' && request.method === 'GET') {
    const material = workspace.collection('materials').doc(identifier(id));
    if (!(await material.get()).exists) throw new ApiError(404, 'Material not found.');
    let query = material.collection('reservations').orderBy('__name__').limit(25);
    if (request.query.cursor) query = query.startAfter(identifier(request.query.cursor));
    const rows = await query.get();
    response.json({reservations: rows.docs.map(d => ({orderId: d.id, quantityMilli: d.data().quantityMilli})), nextCursor: rows.size === 25 ? rows.docs.at(-1).id : null});
    return true;
  }
  if (entity === 'materials' && path.length === 5 && path[4] === 'movements' && request.method === 'GET') {
    const material = workspace.collection('materials').doc(identifier(id));
    if (!(await material.get()).exists) throw new ApiError(404, 'Material not found.');
    let query = material.collection('movements').orderBy('createdAt', 'desc').orderBy('__name__', 'desc').limit(25);
    if (request.query.cursor) {
      const cursor = await material.collection('movements').doc(identifier(request.query.cursor)).get();
      if (!cursor.exists) throw new ApiError(400, 'Movement cursor is invalid.');
      query = query.startAfter(cursor);
    }
    const rows = await query.get();
    response.json({movements: rows.docs.map(d => ({id: d.id, ...d.data()})), nextCursor: rows.size === 25 ? rows.docs.at(-1).id : null});
    return true;
  }
  if (!roles.includes(role)) throw new ApiError(403, 'Only an owner or manager can change studio settings or stock.');
  if (entity === 'profile' && path.length === 3 && request.method === 'PUT') {
    if (role !== 'owner') throw new ApiError(403, 'Only the owner can edit business details.');
    const profile = {legalName: text(body.legalName, 'Business name', {max: 160}), address: text(body.address ?? '', 'Address', {required: false, max: 1000}), phone: text(body.phone ?? '', 'Phone', {required: false, max: 40}), email: text(body.email ?? '', 'Email', {required: false, max: 254}), taxId: text(body.taxId ?? '', 'Tax identifier', {required: false, max: 80})};
    if (profile.email && !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(profile.email)) throw new ApiError(400, 'Enter a valid email.');
    await db.runTransaction(async tx => {
      const old = await tx.get(workspace);
      if (Object.entries(profile).every(([key, value]) => old.data().profile?.[key] === value)) return;
      changed(tx, workspace, 'profile', {profile}); audit(tx, workspace, uid, 'profile.updated', workspace.id);
    });
    response.json(profile); return true;
  }
  if (operationCollections.includes(entity) && path.length === 4 && request.method === 'PUT') {
    const ref = workspace.collection(entity).doc(identifier(id));
    const value = entity === 'materials' ? materialInput(body) : supplierInput(body);
    const result = await db.runTransaction(async tx => {
      const old = await tx.get(ref);
      if (entity === 'materials') {
        if (old.exists && old.data().unit !== value.unit) throw new ApiError(409, 'A material’s unit cannot change. Create a separate material instead.');
        if (value.archived && old.exists && (old.data().quantityMilli || old.data().reservedMilli)) throw new ApiError(409, 'Use or reconcile remaining stock before archiving this material.');
        if (value.supplierId) {
          const supplier = await tx.get(workspace.collection('suppliers').doc(value.supplierId));
          if (!supplier.exists || (supplier.data().archived && (!old.exists || old.data().supplierId !== value.supplierId))) throw new ApiError(400, 'Choose an active supplier.');
        }
      }
      if (old.exists && Object.entries(value).every(([key, value]) => old.data()[key] === value)) return {id: old.id, ...old.data()};
      const record = {...value, ...(entity === 'materials' ? {currency: old.data()?.currency ?? (old.exists ? ((await tx.get(workspace)).data().legacyCurrency ?? 'USD') : ((await tx.get(workspace)).data().currency ?? 'USD')), quantityMilli: old.data()?.quantityMilli ?? 0, reservedMilli: old.data()?.reservedMilli ?? 0} : {}), createdAt: old.data()?.createdAt ?? new Date().toISOString(), updatedAt: new Date().toISOString()};
      tx.set(ref, record); changed(tx, workspace, entity); audit(tx, workspace, uid, `${entity}.saved`, ref.id);
      return {id: ref.id, ...record};
    });
    response.json(result); return true;
  }
  if (entity === 'materials' && path.length === 5 && path[4] === 'movements' && request.method === 'POST') {
    const material = workspace.collection('materials').doc(identifier(id));
    const movement = material.collection('movements').doc(identifier(body.requestId));
    const orderId = body.orderId == null ? null : identifier(body.orderId);
    const linked = ['reserve', 'release', 'useReserved'].includes(body.kind);
    if (linked && !orderId) throw new ApiError(400, 'Choose an order for this reservation.');
    if (!linked && orderId) throw new ApiError(400, 'Use an order reservation to link stock to an order.');
    const note = text(body.note ?? '', 'Note', {required: false, max: 1000});
    const result = await db.runTransaction(async tx => {
      const [old, previous] = await Promise.all([tx.get(material), tx.get(movement)]);
      if (!old.exists) throw new ApiError(404, 'Material not found.');
      if (previous.exists) {
        if (previous.data().kind !== body.kind || previous.data().quantityMilli !== body.quantityMilli || previous.data().orderId !== orderId || previous.data().note !== note) throw new ApiError(409, 'This stock reference was used for another movement.');
        // Return current totals, not totals from before a later movement.
        return {id: old.id, ...old.data()};
      }
      if (old.data().archived) throw new ApiError(409, 'Restore this material before changing stock.');
      let allocation;
      if (linked) {
        const order = await tx.get(workspace.collection('orders').doc(orderId));
        if (!order.exists) throw new ApiError(400, 'Order not found.');
        if (body.kind === 'reserve' && ['cancelled', 'delivered'].includes(order.data().stage)) throw new ApiError(409, 'Closed orders cannot reserve material.');
        allocation = await tx.get(material.collection('reservations').doc(orderId));
      }
      const totals = stockResult(old.data(), allocation?.data()?.quantityMilli ?? 0, body);
      tx.update(material, {quantityMilli: totals.quantityMilli, reservedMilli: totals.reservedMilli});
      if (linked) {
        const ref = material.collection('reservations').doc(orderId);
        if (totals.allocationMilli) tx.set(ref, {quantityMilli: totals.allocationMilli}); else tx.delete(ref);
      }
      tx.create(movement, {kind: body.kind, quantityMilli: body.quantityMilli, orderId, note, createdAt: new Date().toISOString(), recordedBy: uid});
      changed(tx, workspace, 'materials'); audit(tx, workspace, uid, 'stock.moved', movement.id);
      return {id: old.id, ...old.data(), quantityMilli: totals.quantityMilli, reservedMilli: totals.reservedMilli};
    });
    response.status(201).json(result); return true;
  }
  throw new ApiError(404, 'Endpoint not found.');
}
