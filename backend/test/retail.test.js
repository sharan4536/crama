import {test} from 'node:test';
import assert from 'node:assert/strict';
import {
  skuInput,
  initialStockInput,
  stockAdjustInput,
  saleInput,
  computeSaleTotals,
  returnInput,
} from '../retail-domain.js';

test('skuInput validates fields and normalizes SKU code to uppercase', () => {
  const sku = skuInput({
    skuCode: ' cr-lin-01 ',
    name: 'Linen Camp Shirt',
    category: 'Shirts',
    size: 'M',
    color: 'Ivory',
    brand: 'CRAMA Studio',
    costCents: 1800,
    priceCents: 4500,
    minStockQty: 3,
  });
  assert.equal(sku.skuCode, 'CR-LIN-01');
  assert.equal(sku.size, 'M');
  assert.equal(sku.color, 'Ivory');
  assert.equal(initialStockInput({stockQty: 12}), 12);
  assert.throws(() => skuInput({skuCode: 'X', name: 'Shirt', priceCents: 0}), /amount/);
  assert.throws(() => stockAdjustInput({requestId: 'adj1', delta: 0, reason: 'none'}), /zero/);
});

test('saleInput and computeSaleTotals enforce positive sale and inclusive tax', () => {
  const sale = saleInput({
    requestId: 'sale-1',
    items: [{skuId: 'sku-1', qty: 2}],
    discountCents: 200,
    paymentMethod: 'card',
  });
  assert.equal(sale.items.length, 1);
  assert.throws(
    () => saleInput({requestId: 's2', items: [{skuId: 'a', qty: 1}, {skuId: 'a', qty: 2}], paymentMethod: 'cash'}),
    /duplicate SKU/,
  );
  const totals = computeSaleTotals([{lineTotalCents: 11800}], 0, 1800);
  assert.equal(totals.totalCents, 11800);
  assert.equal(totals.subtotalCents, 10000);
  assert.equal(totals.taxCents, 1800);
  assert.throws(() => computeSaleTotals([{lineTotalCents: 1000}], 1000, 0), /Discount/);
});

test('returnInput enforces return vs exchange rules', () => {
  const ret = returnInput({
    requestId: 'ret-1',
    saleId: 'sale-1',
    kind: 'return',
    returnedItems: [{skuId: 'sku-1', qty: 1, restock: true}],
    reason: 'Size mismatch',
  });
  assert.equal(ret.kind, 'return');
  assert.throws(
    () => returnInput({
      requestId: 'ret-2',
      saleId: 'sale-1',
      kind: 'exchange',
      returnedItems: [{skuId: 'sku-1', qty: 1}],
      replacementItems: [],
      reason: 'Need L',
    }),
    /replacement/,
  );
  const ex = returnInput({
    requestId: 'ex-1',
    saleId: 'sale-1',
    kind: 'exchange',
    returnedItems: [{skuId: 'sku-1', qty: 1, restock: true}],
    replacementItems: [{skuId: 'sku-2', qty: 1}],
    paymentMethod: 'upi',
    reason: 'Size M -> L',
  });
  assert.equal(ex.replacementItems.length, 1);
});
