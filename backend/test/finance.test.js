import {test} from 'node:test';
import assert from 'node:assert/strict';
import {inclusiveTax, payrollTotals, date, settingsInput, employeeInput} from '../finance-domain.js';
import {paymentConfig, PaymentProvider, verifyWebhook} from '../payment-provider.js';
import {generateAnswer} from '../integrations.js';
import {enforceEntitlement, entitlementState} from '../entitlements.js';
import {createHmac} from 'node:crypto';
test('inclusive tax uses exact minor units and preserves total at boundaries', () => {
  assert.deepEqual(inclusiveTax(11800, 1800), {subtotalCents: 10000, taxCents: 1800, totalCents: 11800});
  assert.deepEqual(inclusiveTax(1, 10000), {subtotalCents: 1, taxCents: 0, totalCents: 1});
  const maximum = inclusiveTax(9999999999, 1800);
  assert.equal(maximum.subtotalCents + maximum.taxCents, 9999999999);
  assert.throws(() => inclusiveTax(-1, 1800)); assert.throws(() => inclusiveTax(1.5, 0));
  assert.throws(() => date('2026-02-30')); assert.equal(date('2024-02-29'), '2024-02-29');
});
test('payroll accounts for half days and paid leave, requires complete attendance, and never yields negative pay', () => {
  const attendance = [{status: 'present'}, {status: 'halfDay'}, {status: 'absent'}, {status: 'leave', paid: true}];
  const totals = payrollTotals({payBasis: 'monthly', rateCents: 300000}, attendance, {workingDays: 4, additionsCents: 10000, deductionsCents: 7500});
  assert.equal(totals.baseCents, 187500); assert.equal(totals.netCents, 190000);
  assert.equal(payrollTotals({payBasis: 'daily', rateCents: 1001}, [{status: 'halfDay'}], {workingDays: 1}).netCents, 501);
  assert.throws(() => payrollTotals({payBasis: 'monthly', rateCents: 1000}, attendance, {workingDays: 26}));
  assert.throws(() => payrollTotals({payBasis: 'daily', rateCents: 100}, [{status: 'absent'}], {workingDays: 1, deductionsCents: 1}));
  assert.throws(() => employeeInput({name: 'Name', payBasis: 'weekly', startDate: '2026-01-01', rateCents: 100}));
  assert.throws(() => settingsInput({country: 'IN', currency: 'JPY', taxMode: 'none'}));
});
test('signed webhooks reject tampering, malformed digests and stale Stripe timestamps', () => {
  const raw = Buffer.from('{"event":"test"}'), secret = 'fictional-test-webhook-secret', time = 1796500000;
  const signature = createHmac('sha256', secret).update(`${time}.`).update(raw).digest('hex');
  assert.equal(verifyWebhook('stripe', raw, {'stripe-signature': `t=${time},v1=${signature}`}, secret, time * 1000), true);
  assert.equal(verifyWebhook('stripe', Buffer.from('{}'), {'stripe-signature': `t=${time},v1=${signature}`}, secret, time * 1000), false);
  assert.equal(verifyWebhook('stripe', raw, {'stripe-signature': `t=${time},v1=${signature}`}, secret, (time + 301) * 1000), false);
  assert.equal(verifyWebhook('stripe', raw, {'stripe-signature': `t=${time},v1=a`}, secret, time * 1000), false);
  const razorpay = createHmac('sha256', secret).update(raw).digest('hex');
  assert.equal(verifyWebhook('razorpay', raw, {'x-razorpay-signature': razorpay}, secret), true);
  assert.equal(verifyWebhook('razorpay', raw, {'x-razorpay-signature': 'wrong'}, secret), false);
});
test('payment configuration cannot silently use live keys as test mode', () => {
  const env = {CRAMA_PAYMENT_PROVIDER: 'stripe', CRAMA_PAYMENT_API_KEY: 'sk_live_fictional', CRAMA_PAYMENT_WEBHOOK_SECRET: 'fictional', CRAMA_PAYMENT_MODE: 'test', CRAMA_APP_RETURN_URL: 'https://example.test'};
  assert.equal(paymentConfig(env).configured, false);
  assert.equal(paymentConfig({...env, CRAMA_PAYMENT_API_KEY: 'sk_test_fictional'}).configured, true);
  assert.equal(paymentConfig({...env, CRAMA_PAYMENT_MODE: 'live', CRAMA_APP_RETURN_URL: 'http://localhost:4546'}).configured, false);
});
test('checkout uses server amounts and a stable Stripe idempotency key; no customer contacts are sent', async () => {
  const sent = [];
  const provider = new PaymentProvider({provider: 'stripe', key: 'sk_test_fictional', returnUrl: 'https://example.test'}, async (url, request) => {
    sent.push({url, ...request}); return new Response(JSON.stringify({id: 'cs_fictional', url: 'https://checkout.stripe.com/fake'}), {status: 200});
  });
  const job = {id: 'request_1', workspaceId: 'studio_1', kind: 'payment', orderId: 'ORD-0001', amountCents: 1200, currency: 'INR'};
  await provider.createCheckout(job, true); await provider.createCheckout(job, false);
  assert.equal(sent[0].headers['Idempotency-Key'], sent[1].headers['Idempotency-Key']);
  const fields = new URLSearchParams(sent[0].body);
  assert.equal(fields.get('line_items[0][price_data][unit_amount]'), '1200');
  assert.equal(fields.get('line_items[0][price_data][currency]'), 'inr');
  assert.equal(fields.has('customer_email'), false);
});
test('AI adapters cap output and do not store OpenAI responses or expose keys to the response', async () => {
  let sent;
  const answer = await generateAnswer({provider: 'openai', key: 'fictional-api-key', model: 'configured-model'}, 'What next?', {activeOrders: 2}, async (url, request) => {
    sent = {url, ...request}; return new Response(JSON.stringify({output: [{content: [{type: 'output_text', text: 'Review active orders.'}]}]}));
  });
  assert.equal(answer, 'Review active orders.');
  const body = JSON.parse(sent.body); assert.equal(body.max_output_tokens, 600); assert.equal(body.store, false); assert.equal(body.tools, undefined);
  assert.equal(JSON.stringify(body).includes('fictional-api-key'), false);
  assert.equal(await generateAnswer({provider: 'gemini', key: 'fictional', model: 'configured-model'}, 'Question', {}, async () => new Response(JSON.stringify({candidates: [{content: {parts: [{text: 'A suggestion.'}]}}]}))), 'A suggestion.');
});

test('subscription enforcement is opt-in, requires configuration and ignores client claims', () => {
  assert.doesNotThrow(() => enforceEntitlement({}, false, false));
  assert.throws(() => enforceEntitlement({}, true, false), e => e.status === 503);
  assert.throws(() => enforceEntitlement({}, true, true), e => e.status === 403);
  assert.throws(() => enforceEntitlement({subscription: {entitled: true, status: 'canceled'}}, true, true), e => e.status === 403);
  assert.deepEqual(entitlementState({subscription: {entitled: true, status: 'active'}}, true), {subscriptionRequired: true, canWrite: true});
});
test('Vertex adapter uses short-lived credentials without a client API key', async () => {
  let seen;
  const result = await generateAnswer({provider: 'vertex', projectId: 'demo-crama', model: 'configured-model'}, 'Question', {}, async (url, request) => { seen = {url, request}; return new Response(JSON.stringify({candidates: [{content: {parts: [{text: 'A suggestion.'}]}}]})); }, async () => 'fictional-short-lived-token');
  assert.equal(result, 'A suggestion.'); assert.match(seen.url, /projects\/demo-crama\/locations\/global/);
  assert.equal(seen.request.headers.Authorization, 'Bearer fictional-short-lived-token'); assert.equal(seen.request.headers['x-goog-api-key'], undefined);
});
