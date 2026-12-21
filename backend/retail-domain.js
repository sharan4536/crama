import {ApiError, identifier, text, money} from './domain.js';
import {integer, inclusiveTax} from './finance-domain.js';

export const retailCollections = ['retail_skus', 'retail_sales', 'retail_returns'];
const paymentMethods = ['cash', 'card', 'upi', 'split', 'other'];

export function skuInput(body) {
  const skuCode = text(body.skuCode ?? '', 'SKU / Barcode', {max: 60}).toUpperCase();
  return {
    skuCode,
    name: text(body.name, 'Product name', {max: 120}),
    category: text(body.category ?? 'Ready-to-Wear', 'Category', {max: 60}),
    size: text(body.size ?? 'Free Size', 'Size', {max: 30}),
    color: text(body.color ?? 'Assorted', 'Color', {max: 40}),
    brand: text(body.brand ?? '', 'Brand / Collection', {required: false, max: 80}),
    costCents: money(body.costCents ?? 0),
    priceCents: money(body.priceCents, {positive: true}),
    minStockQty: integer(body.minStockQty ?? 0, 'Low-stock threshold', 0, 1000000),
    archived: body.archived === true,
  };
}

export function initialStockInput(body) {
  return integer(body.stockQty ?? 0, 'Opening stock', 0, 1000000);
}

export function stockAdjustInput(body) {
  const requestId = identifier(body.requestId);
  const delta = integer(body.delta, 'Stock adjustment', -1000000, 1000000);
  if (delta === 0) throw new ApiError(400, 'Stock adjustment cannot be zero.');
  return {
    requestId,
    delta,
    reason: text(body.reason ?? '', 'Adjustment reason', {max: 500}),
  };
}

export function saleInput(body) {
  const requestId = identifier(body.requestId);
  const customerId = body.customerId == null ? null : identifier(body.customerId);
  if (!Array.isArray(body.items) || body.items.length < 1 || body.items.length > 50) {
    throw new ApiError(400, 'Add at least one item to complete the sale.');
  }
  const seen = new Set();
  const items = body.items.map(raw => {
    if (!raw || typeof raw !== 'object') throw new ApiError(400, 'Invalid sale item.');
    const skuId = identifier(raw.skuId);
    if (seen.has(skuId)) throw new ApiError(400, 'Combine duplicate SKU lines before checkout.');
    seen.add(skuId);
    return {
      skuId,
      qty: integer(raw.qty, 'Quantity', 1, 10000),
    };
  });
  const discountCents = money(body.discountCents ?? 0);
  const paymentMethod = paymentMethods.includes(body.paymentMethod) ? body.paymentMethod : null;
  if (!paymentMethod) throw new ApiError(400, 'Choose a valid payment method.');
  return {
    requestId,
    customerId,
    items,
    discountCents,
    paymentMethod,
    notes: text(body.notes ?? '', 'Notes', {required: false, max: 500}),
  };
}

export function computeSaleTotals(pricedItems, discountCents, taxBps) {
  const grossCents = pricedItems.reduce((sum, item) => sum + item.lineTotalCents, 0);
  money(grossCents, {positive: true});
  if (discountCents >= grossCents) {
    throw new ApiError(400, 'Discount must be less than the item subtotal.');
  }
  const totalCents = grossCents - discountCents;
  const tax = inclusiveTax(totalCents, taxBps);
  return {
    grossCents,
    discountCents,
    subtotalCents: tax.subtotalCents,
    taxCents: tax.taxCents,
    totalCents: tax.totalCents,
  };
}

export function returnInput(body) {
  const requestId = identifier(body.requestId);
  const saleId = identifier(body.saleId);
  if (!['return', 'exchange'].includes(body.kind)) {
    throw new ApiError(400, 'Choose return or exchange.');
  }
  if (!Array.isArray(body.returnedItems) || body.returnedItems.length < 1 || body.returnedItems.length > 50) {
    throw new ApiError(400, 'Select at least one item to return.');
  }
  const returnedSeen = new Set();
  const returnedItems = body.returnedItems.map(raw => {
    if (!raw || typeof raw !== 'object') throw new ApiError(400, 'Invalid return item.');
    const skuId = identifier(raw.skuId);
    if (returnedSeen.has(skuId)) throw new ApiError(400, 'Duplicate SKU in return items.');
    returnedSeen.add(skuId);
    return {
      skuId,
      qty: integer(raw.qty, 'Return quantity', 1, 10000),
      restock: raw.restock !== false,
    };
  });
  const rawReplacement = body.replacementItems ?? [];
  if (!Array.isArray(rawReplacement) || rawReplacement.length > 50) {
    throw new ApiError(400, 'Replacement items list is invalid.');
  }
  if (body.kind === 'return' && rawReplacement.length > 0) {
    throw new ApiError(400, 'A return cannot include replacement items; use exchange.');
  }
  if (body.kind === 'exchange' && rawReplacement.length === 0) {
    throw new ApiError(400, 'Choose at least one replacement item for an exchange.');
  }
  const replacementSeen = new Set();
  const replacementItems = rawReplacement.map(raw => {
    if (!raw || typeof raw !== 'object') throw new ApiError(400, 'Invalid replacement item.');
    const skuId = identifier(raw.skuId);
    if (replacementSeen.has(skuId)) throw new ApiError(400, 'Combine duplicate replacement SKU lines.');
    replacementSeen.add(skuId);
    return {
      skuId,
      qty: integer(raw.qty, 'Replacement quantity', 1, 10000),
    };
  });
  const paymentMethod = paymentMethods.includes(body.paymentMethod ?? 'cash') ? (body.paymentMethod ?? 'cash') : null;
  if (!paymentMethod) throw new ApiError(400, 'Choose a valid settlement method.');
  return {
    requestId,
    saleId,
    kind: body.kind,
    returnedItems,
    replacementItems,
    paymentMethod,
    reason: text(body.reason, 'Reason', {max: 500}),
  };
}
