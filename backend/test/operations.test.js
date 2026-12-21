import {test} from 'node:test';
import assert from 'node:assert/strict';
import {quantity, stockResult, materialInput, supplierInput} from '../operations.js';
test('fixed-point stock prevents negative balances, overreservation and integer overflow', () => {
  const stock = {quantityMilli: 10000, reservedMilli: 4000};
  assert.deepEqual(stockResult(stock, 4000, {kind: 'useReserved', quantityMilli: 1500}), {quantityMilli: 8500, reservedMilli: 2500, allocationMilli: 2500});
  for (const body of [{kind: 'reserve', quantityMilli: 6001}, {kind: 'use', quantityMilli: 6001}, {kind: 'release', quantityMilli: 4001}, {kind: 'useReserved', quantityMilli: 4001}, {kind: 'receive', quantityMilli: 0}, {kind: 'receive', quantityMilli: 0.5}, {kind: 'bad', quantityMilli: 1}]) assert.throws(() => stockResult(stock, 4000, body));
  assert.throws(() => stockResult({quantityMilli: 1000000000, reservedMilli: 0}, 0, {kind: 'receive', quantityMilli: 1}));
  for (const value of ['1000', -1, NaN, Infinity, 1000000001]) assert.throws(() => quantity(value));
});
test('inventory inputs enforce supported units and bounded fields', () => {
  assert.throws(() => materialInput({name: 'Silk', unit: 'unknown'}));
  assert.throws(() => supplierInput({name: 'Mill', email: 'bad'}));
  assert.equal(materialInput({name: 'Silk', unit: 'm', costCents: 100}).quantityMilli, undefined, 'Quantity cannot be edited through metadata');
});
