import {test} from 'node:test';
import assert from 'node:assert/strict';
import {initializeApp} from 'firebase-admin/app';
import {getAuth} from 'firebase-admin/auth';
import {getFirestore, FieldValue} from 'firebase-admin/firestore';
import {createHmac} from 'node:crypto';
import {handleIntegrations, handleWebhook} from '../integrations.js';
if (!process.env.FIRESTORE_EMULATOR_HOST || !process.env.FIREBASE_AUTH_EMULATOR_HOST) throw Error('Emulators are required.');
initializeApp({projectId: 'demo-crama'});
const db = getFirestore('crama'), auth = getAuth();
const api = 'http://127.0.0.1:5001/demo-crama/asia-south1/cramaApi';
async function user(prefix) {
  const u = await auth.createUser({email: `${prefix}-${Date.now()}-${Math.random().toString(16).slice(2)}@example.test`, password: 'emulator-password-123', emailVerified: true});
  const r = await fetch('http://127.0.0.1:9099/identitytoolkit.googleapis.com/v1/accounts:signInWithPassword?key=demo-key', {method: 'POST', headers: {'Content-Type': 'application/json'}, body: JSON.stringify({email: u.email, password: 'emulator-password-123', returnSecureToken: true})});
  return {...u, token: (await r.json()).idToken};
}
async function request(token, method, path, body) {
  const r = await fetch(`${api}/${path}`, {method, headers: {'Content-Type': 'application/json', Authorization: `Bearer ${token}`}, body: body == null ? undefined : JSON.stringify(body)});
  return {status: r.status, data: [204, 304].includes(r.status) ? null : await r.json()};
}
async function studio(prefix = 'finance') {
  const owner = await user(prefix), created = await request(owner.token, 'POST', 'workspaces', {name: 'Finance Atelier'});
  assert.equal(created.status, 201, JSON.stringify(created.data));
  return {owner, prefix: `workspaces/${created.data.id}`, ref: db.doc(`crama_v1_workspaces/${created.data.id}`)};
}
const settings = {country: 'IN', currency: 'INR', timeZone: 'Asia/Kolkata', taxMode: 'inclusive', taxBps: 1800, taxLabel: 'Configured tax', invoicePrefix: 'CRM'};
async function order(studio, id = 'order-draft', currency = 'USD', depositCents = 2000) {
  const customer = await request(studio.owner.token, 'POST', `${studio.prefix}/customers`, {requestId: 'customer', name: 'Finance Customer'});
  const created = await request(studio.owner.token, 'POST', `${studio.prefix}/orders`, {id, customerId: customer.data.id, garmentId: 'leather-holdall', priceCents: 11800, depositCents, currency, dueDate: '2030-01-18'});
  assert.equal(created.status, 201, JSON.stringify(created.data)); return created.data;
}
test('country/currency changes preserve old records; payroll is reviewed, locked, private and correctable before payment', async () => {
  const s = await studio();
  const oldOrder = await order(s);
  const employee = {name: 'Test employee', role: 'Tailor', phone: '', startDate: '2000-01-01', payBasis: 'monthly', rateCents: 300000};
  assert.equal((await request(s.owner.token, 'PUT', `${s.prefix}/employees/employee`, employee)).data.currency, 'USD');
  assert.equal((await request(s.owner.token, 'PUT', `${s.prefix}/finance-settings`, settings)).status, 200);
  assert.equal((await request(s.owner.token, 'PUT', `${s.prefix}/employees/employee`, {...employee, name: 'Renamed employee'})).data.currency, 'USD');
  const newOrder = await order(s, 'new-currency-order', 'INR');
  const month = new Date(Date.UTC(new Date().getUTCFullYear(), new Date().getUTCMonth() - 1, 1)).toISOString().slice(0, 7);
  const statuses = ['present', 'halfDay', 'absent', 'leave'];
  for (let i = 0; i < 4; i++) {
    const r = await request(s.owner.token, 'PUT', `${s.prefix}/attendance`, {employeeId: 'employee', date: `${month}-0${i + 1}`, status: statuses[i], paid: i === 3});
    assert.equal(r.status, 200, JSON.stringify(r.data));
  }
  const command = {requestId: 'payroll-1', employeeId: 'employee', month, workingDays: 4, additionsCents: 10000, deductionsCents: 7500};
  const preview = await request(s.owner.token, 'POST', `${s.prefix}/payroll/preview`, command);
  assert.equal(preview.status, 200, JSON.stringify(preview.data)); assert.equal(preview.data.netCents, 190000);
  assert.equal((await s.ref.collection('payroll').get()).size, 0, 'Preview must not issue payroll');
  const issued = await request(s.owner.token, 'POST', `${s.prefix}/payroll`, {...command, expectedNetCents: preview.data.netCents, expectedBaseCents: preview.data.baseCents, expectedRateCents: preview.data.rateCents});
  assert.equal(issued.status, 200, JSON.stringify(issued.data)); assert.equal(issued.data.currency, 'USD');
  assert.equal((await request(s.owner.token, 'POST', `${s.prefix}/payroll`, command)).data.id, issued.data.id);
  assert.equal((await request(s.owner.token, 'PUT', `${s.prefix}/attendance`, {employeeId: 'employee', date: `${month}-01`, status: 'absent'})).status, 409);
  assert.equal((await request(s.owner.token, 'PATCH', `${s.prefix}/payroll/payroll-1`, {action: 'void', reason: 'Attendance correction'})).status, 200);
  assert.equal((await request(s.owner.token, 'PUT', `${s.prefix}/attendance`, {employeeId: 'employee', date: `${month}-01`, status: 'absent'})).status, 200);
  const replacement = await request(s.owner.token, 'POST', `${s.prefix}/payroll`, {...command, requestId: 'payroll-2'});
  assert.equal(replacement.data.netCents, 115000);
  assert.equal((await request(s.owner.token, 'PATCH', `${s.prefix}/payroll/payroll-2`, {action: 'paid', reference: 'external-bank-reference'})).status, 200);
  assert.equal((await request(s.owner.token, 'PATCH', `${s.prefix}/payroll/payroll-2`, {action: 'void', reason: 'Not allowed'})).status, 409);
  const expense = {requestId: 'expense-1', date: month + '-01', category: 'Rent', vendor: 'Landlord', description: 'Monthly rent', amountCents: 10000, reference: 'rent-ref'};
  assert.equal((await request(s.owner.token, 'POST', `${s.prefix}/expenses`, expense)).data.currency, 'INR');
  assert.equal((await request(s.owner.token, 'POST', `${s.prefix}/expenses`, {...expense, amountCents: 20000})).status, 409);
  const before = await request(s.owner.token, 'GET', `${s.prefix}/snapshot`);
  assert.equal(before.data.orders.find(o => o.id === oldOrder.id).currency, 'USD');
  assert.equal(before.data.orders.find(o => o.id === newOrder.id).currency, 'INR');
  await request(s.owner.token, 'PATCH', `${s.prefix}/expenses/expense-1`, {action: 'void', reason: 'Entered twice'});
  const query = new URLSearchParams({role: 'owner', revision: before.data.workspace.revision, ...Object.fromEntries(Object.entries(before.data.workspace.collectionRevisions).map(([k,v]) => [`${k}Revision`, v]))});
  const delta = await request(s.owner.token, 'GET', `${s.prefix}/snapshot?${query}`);
  assert.deepEqual(delta.data.deltas, ['expenses']); assert.equal(delta.data.expenses.length, 1); assert.equal(delta.data.expenses[0].status, 'void');
  await s.ref.collection('members').doc(s.owner.uid).update({role: 'staff'});
  const privateView = await request(s.owner.token, 'GET', `${s.prefix}/snapshot?${query}`);
  for (const key of ['employees', 'attendance', 'payroll', 'expenses', 'credits']) assert.deepEqual(privateView.data[key], [], 'Role downgrade must clear cached private data');
  assert.equal(privateView.data.workspace.memberRole, 'staff');
  assert.equal((await request(s.owner.token, 'POST', `${s.prefix}/expenses`, expense)).status, 403);
});
test('invoices freeze seller/tax details, allocate once, and credit/refund retries cannot change historical money', async () => {
  const s = await studio('invoice'), commission = await order(s);
  await request(s.owner.token, 'PUT', `${s.prefix}/profile`, {legalName: 'Original Atelier', address: 'Original address'});
  await request(s.owner.token, 'PUT', `${s.prefix}/finance-settings`, settings);
  const command = {orderId: commission.id, billingAddress: 'Customer address', buyerTaxId: '', itemTaxCode: ''};
  const [a,b] = await Promise.all([request(s.owner.token, 'POST', `${s.prefix}/invoices`, command), request(s.owner.token, 'POST', `${s.prefix}/invoices`, command)]);
  assert.equal(a.status, 200, JSON.stringify(a.data)); assert.equal(a.data.number, b.data.number);
  assert.equal(a.data.currency, 'USD'); assert.equal(a.data.subtotalCents, 10000); assert.equal(a.data.taxCents, 1800);
  assert.equal((await s.ref.get()).data().nextInvoiceNumber, 2);
  await request(s.owner.token, 'PUT', `${s.prefix}/profile`, {legalName: 'New legal name', address: 'New address'});
  await request(s.owner.token, 'PUT', `${s.prefix}/finance-settings`, {...settings, taxBps: 0});
  const repeated = await request(s.owner.token, 'POST', `${s.prefix}/invoices`, command);
  assert.equal(repeated.data.seller.legalName, 'Original Atelier'); assert.equal(repeated.data.taxCents, 1800);
  const credit = {requestId: 'credit-1', invoiceId: a.data.id, amountCents: 1180, refundCents: 0, reason: 'Alteration allowance'};
  assert.equal((await request(s.owner.token, 'POST', `${s.prefix}/credits`, credit)).data.taxCents, 180);
  assert.equal((await request(s.owner.token, 'POST', `${s.prefix}/credits`, credit)).status, 200);
  assert.equal((await request(s.owner.token, 'POST', `${s.prefix}/credits`, {...credit, amountCents: 1181})).status, 409);
  assert.equal((await request(s.owner.token, 'POST', `${s.prefix}/credits`, {...credit, requestId: 'credit-too-big', amountCents: 11800})).status, 409);
  const paid = await request(s.owner.token, 'POST', `${s.prefix}/orders/${commission.id}/payments`, {requestId: 'remainder', amountCents: 8620}); assert.equal(paid.status, 204, JSON.stringify(paid.data));
  assert.equal((await request(s.owner.token, 'POST', `${s.prefix}/credits`, {...credit, requestId: 'need-refund'})).status, 409);
  const refund = await request(s.owner.token, 'POST', `${s.prefix}/credits`, {...credit, requestId: 'refunded', refundCents: 1180, reference: 'refund-already-paid'});
  assert.equal(refund.status, 200, JSON.stringify(refund.data));
  const current = (await s.ref.collection('orders').doc(commission.id).get()).data();
  assert.equal(current.creditedCents, 2360); assert.equal(current.refundedCents, 1180); assert.equal(current.priceCents, 11800); assert.equal(current.paidCents, 10620);
});
test('email-bound invitations enforce roles, acceptance, replay safety and owner protections', async () => {
  const s = await studio('team'), invitee = await user('invitee'), other = await user('other');
  const token = 'A'.repeat(43), code = `${s.ref.id}.${token}`;
  const invite = await request(s.owner.token, 'POST', `${s.prefix}/team-invitations`, {email: invitee.email, role: 'manager', token});
  assert.equal(invite.status, 200, JSON.stringify(invite.data));
  assert.equal((await request(other.token, 'POST', 'workspaces/join', {code})).status, 403);
  assert.equal((await request(invitee.token, 'POST', 'workspaces/join', {code})).status, 200);
  assert.equal((await request(invitee.token, 'POST', 'workspaces/join', {code})).status, 200);
  assert.equal((await request(invitee.token, 'POST', `${s.prefix}/team-invitations`, {email: other.email, role: 'manager', token: 'B'.repeat(43)})).status, 403);
  assert.equal((await request(s.owner.token, 'PATCH', `${s.prefix}/team-members/${s.owner.uid}`, {role: 'staff'})).status, 403);
  assert.equal((await request(s.owner.token, 'PATCH', `${s.prefix}/team-members/${invitee.uid}`, {role: 'staff'})).status, 200);
  assert.equal((await request(invitee.token, 'GET', `${s.prefix}/snapshot?role=manager`)).data.workspace.memberRole, 'staff');
  await request(s.owner.token, 'PATCH', `${s.prefix}/team-members/${invitee.uid}`, {role: 'revoke'});
  assert.equal((await request(invitee.token, 'GET', `${s.prefix}/snapshot`)).status, 403);
});
const changed = (tx, workspace, keys, fields = {}) => tx.update(workspace, {...fields, revision: FieldValue.increment(1), ...Object.fromEntries((Array.isArray(keys) ? keys : [keys]).map(k => [`collectionRevisions.${k}`, FieldValue.increment(1)]))});
const audit = (tx, workspace, actor, action, target) => tx.set(workspace.collection('audit').doc(), {actor, action, target});
function response() { return {json(value) { this.data = value; return this; }}; }
function context(s, method, path, body, fake) { return {db, workspace: s.ref, uid: s.owner.uid, role: 'owner', changed, audit, request: {method}, response: response(), path: ['workspaces', s.ref.id, ...path.split('/')], body, providerFactory: () => fake}; }
async function configured(work, overrides = {}) {
  const env = {CRAMA_PAYMENT_PROVIDER: 'stripe', CRAMA_PAYMENT_API_KEY: 'sk_test_fictional', CRAMA_PAYMENT_WEBHOOK_SECRET: 'fictional-secret', CRAMA_PAYMENT_MODE: 'test', CRAMA_APP_RETURN_URL: 'https://example.test', CRAMA_SUBSCRIPTION_PLANS: '[{"id":"studio","name":"Studio","providerId":"price_studio"}]', CRAMA_AI_PROVIDER: 'openai', CRAMA_AI_API_KEY: 'fictional-ai-key', CRAMA_AI_MODEL: 'configured-model', CRAMA_AI_DAILY_LIMIT: '2', ...overrides};
  const before = Object.fromEntries(Object.keys(env).map(k => [k, process.env[k]])); Object.assign(process.env, env);
  try { await work(); } finally { for (const [key,value] of Object.entries(before)) { if (value == null) delete process.env[key]; else process.env[key] = value; } }
}
class FakeProvider {
  sessions = new Map(); subscriptions = new Map(); creations = 0;
  async createCheckout(job) {
    const id = `cs_${job.id}`;
    if (!this.sessions.has(id)) { this.creations++; this.sessions.set(id, {id, status: 'open', payment_status: 'unpaid', amount_total: job.amountCents, currency: job.currency?.toLowerCase(), metadata: {workspaceId: job.workspaceId, requestId: job.id, orderId: job.orderId}}); }
    return {providerId: id, url: `https://checkout.stripe.com/${id}`};
  }
  async request(method, path) { const value = this.sessions.get(path.split('/').pop()); if (!value) throw Error('Unknown provider object'); return value; }
  async cancelPayment(job) { const value = this.sessions.get(job.providerId); if (value.payment_status === 'paid') throw Error('Already paid'); value.status = 'expired'; }
  async subscription(id) { return this.subscriptions.get(id); }
  async cancelSubscription(id) { this.subscriptions.get(id).cancel_at_period_end = true; }
  async planDetails(plan) { return {id: plan.id, name: plan.name, amountCents: 1000, currency: 'USD', interval: 'month', intervalCount: 1}; }
}
async function webhook(s, fake, event) {
  const rawBody = Buffer.from(JSON.stringify(event)), time = Math.floor(Date.now() / 1000), signature = createHmac('sha256', 'fictional-secret').update(`${time}.`).update(rawBody).digest('hex');
  const ctx = {request: {method: 'POST', url: '/webhooks/stripe', rawBody, body: event, headers: {'stripe-signature': `t=${time},v1=${signature}`}}, response: response(), db, changed, audit, providerFactory: () => fake};
  await handleWebhook(ctx); return ctx.response.data;
}
test('checkout holds prevent duplicate collections; verified webhooks record a payment exactly once', async () => configured(async () => {
  const s = await studio('gateway'), commission = await order(s), fake = new FakeProvider();
  const ctx = context(s, 'POST', 'checkout', {orderId: commission.id, requestId: 'checkout-1'}, fake);
  await handleIntegrations(ctx); assert.equal(ctx.response.data.mode, 'test');
  const again = context(s, 'POST', 'checkout', {orderId: commission.id, requestId: 'checkout-2'}, fake); await handleIntegrations(again);
  assert.equal(fake.creations, 1); assert.equal(ctx.response.data.url, again.response.data.url);
  assert.equal((await request(s.owner.token, 'POST', `${s.prefix}/orders/${commission.id}/payments`, {requestId: 'manual', amountCents: 100})).status, 409);
  assert.equal((await request(s.owner.token, 'PATCH', `${s.prefix}/orders/${commission.id}`, {stage: 'cancelled'})).status, 409);
  const remote = fake.sessions.get('cs_checkout-1'); remote.payment_status = 'paid'; remote.status = 'complete';
  const event = {id: 'evt_1', type: 'checkout.session.completed', data: {object: remote}};
  await webhook(s, fake, event); await webhook(s, fake, {...event, id: 'evt_duplicate'});
  const saved = (await s.ref.collection('orders').doc(commission.id).get()).data();
  assert.equal(saved.paidCents, 11800); assert.equal(saved.activeCheckoutId, null);
  assert.equal((await s.ref.collection('orders').doc(commission.id).collection('payments').get()).size, 2, 'One deposit and one gateway receipt');
  const other = await order(s, 'cancel-link');
  await handleIntegrations(context(s, 'POST', 'checkout', {orderId: other.id, requestId: 'cancel-me'}, fake));
  const cancel = context(s, 'POST', 'checkout/cancel', {orderId: other.id}, fake); await handleIntegrations(cancel);
  assert.equal(cancel.response.data.status, 'expired'); assert.equal((await s.ref.collection('orders').doc(other.id).get()).data().activeCheckoutId, null);
}));
test('subscription status follows current provider state and ignores a stale event from a replaced subscription', async () => configured(async () => {
  const s = await studio('subscription'), fake = new FakeProvider();
  await handleIntegrations(context(s, 'POST', 'subscription', {planId: 'studio', requestId: 'subscription-1'}, fake));
  const sub = {id: 'sub_1', status: 'incomplete', customer: 'cus_1', metadata: {workspaceId: s.ref.id, requestId: 'subscription-1'}, items: {data: [{price: {id: 'price_studio'}}]}};
  fake.subscriptions.set(sub.id, sub);
  const event = {id: 'evt_sub', type: 'customer.subscription.created', data: {object: sub}};
  await webhook(s, fake, event);
  assert.equal((await s.ref.get()).data().subscription.entitled, false); assert.equal((await s.ref.get()).data().activeSubscriptionRequest, 'subscription-1');
  sub.status = 'active'; await webhook(s, fake, {...event, type: 'customer.subscription.updated'});
  assert.equal((await s.ref.get()).data().subscription.entitled, true);
  await handleIntegrations(context(s, 'POST', 'subscription/cancel', {}, fake));
  assert.equal((await s.ref.get()).data().subscription.cancelScheduled, true);
  sub.status = 'canceled'; delete sub.metadata; await webhook(s, fake, {...event, type: 'customer.subscription.deleted'});
  assert.equal((await s.ref.get()).data().subscription.entitled, false);
  await handleIntegrations(context(s, 'POST', 'subscription', {planId: 'studio', requestId: 'subscription-2'}, fake));
  const next = {...sub, id: 'sub_2', status: 'incomplete', metadata: {workspaceId: s.ref.id, requestId: 'subscription-2'}}; fake.subscriptions.set(next.id, next);
  await webhook(s, fake, {type: 'customer.subscription.created', data: {object: next}});
  await webhook(s, fake, {...event, type: 'customer.subscription.deleted'});
  assert.equal((await s.ref.get()).data().subscription.providerId, 'sub_2');
}));
test('AI requests are cached, rate limited, daily capped and receive only aggregate context', async () => configured(async () => {
  const s = await studio('ai'); let calls = 0;
  const make = id => ({...context(s, 'POST', 'ai', {requestId: id, question: 'What next?'}, new FakeProvider()), answer: async (config, question, summary) => { calls++; assert.deepEqual(Object.keys(summary).sort(), ['activeOrders', 'customerCount', 'materialCount', 'orderCount']); return 'A real adapter result for this test.'; }});
  const first = make('question-1'); await handleIntegrations(first); await handleIntegrations(make('question-1')); assert.equal(calls, 1);
  await assert.rejects(handleIntegrations(make('too-fast')), e => e.status === 429);
  const day = new Date().toISOString().slice(0, 10); await s.ref.collection('ai_usage').doc(day).update({lastRequestAt: 0});
  await handleIntegrations(make('question-2')); assert.equal(calls, 2);
  await assert.rejects(handleIntegrations(make('daily-cap')), e => e.status === 429);
  assert.equal((await s.ref.collection('ai_usage').doc(day).get()).data().used, 2);
}));

test('Razorpay signed payment-link events reconcile against the provider and cannot double-credit an order', async () => configured(async () => {
  const s = await studio('razorpay'), commission = await order(s, 'razor-order', 'INR');
  const remote = {id: 'plink_test', status: 'created', amount_paid: 0, currency: 'INR', notes: {workspaceId: s.ref.id, requestId: 'razor-request', orderId: commission.id}};
  const fake = {
    async createCheckout() { return {providerId: remote.id, url: 'https://rzp.io/fictional-test'}; },
    async request() { return remote; },
  };
  await handleIntegrations(context(s, 'POST', 'checkout', {orderId: commission.id, requestId: 'razor-request'}, fake));
  remote.status = 'paid'; remote.amount_paid = 9800;
  const body = {event: 'payment_link.paid', payload: {payment_link: {entity: remote}}}, rawBody = Buffer.from(JSON.stringify(body));
  const signature = createHmac('sha256', 'fictional-secret').update(rawBody).digest('hex');
  const ctx = {request: {method: 'POST', url: '/webhooks/razorpay', body, rawBody, headers: {'x-razorpay-signature': signature}}, response: response(), db, changed, audit, providerFactory: () => fake};
  await handleWebhook(ctx); await handleWebhook(ctx);
  assert.equal((await s.ref.collection('orders').doc(commission.id).get()).data().paidCents, 11800);
  assert.equal((await s.ref.collection('orders').doc(commission.id).collection('payments').get()).size, 2);
}, {CRAMA_PAYMENT_PROVIDER: 'razorpay', CRAMA_PAYMENT_KEY_ID: 'rzp_test_fictional', CRAMA_PAYMENT_API_KEY: 'fictional-razor-secret', CRAMA_SUBSCRIPTION_PLANS: '[]'}));

test('a definite provider rejection releases holds, but an uncertain response keeps the order protected', async () => configured(async () => {
  const s = await studio('provider-failure'), first = await order(s), second = await order(s, 'uncertain-order');
  const rejected = {async createCheckout() { const error = new Error('Provider rejected'); error.providerRejected = true; throw error; }};
  await assert.rejects(handleIntegrations(context(s, 'POST', 'checkout', {orderId: first.id, requestId: 'rejected'}, rejected)));
  assert.equal((await s.ref.collection('orders').doc(first.id).get()).data().activeCheckoutId, null);
  const uncertain = {async createCheckout() { throw Error('Unknown network outcome'); }};
  await assert.rejects(handleIntegrations(context(s, 'POST', 'checkout', {orderId: second.id, requestId: 'uncertain'}, uncertain)));
  assert.equal((await s.ref.collection('orders').doc(second.id).get()).data().activeCheckoutId, 'uncertain');
}));
test('a payment catalog failure does not disable an independently configured AI service', async () => configured(async () => {
  const s = await studio('catalog');
  const ctx = context(s, 'GET', 'integrations', {}, {async planDetails() { throw Error('Provider unavailable'); }});
  await handleIntegrations(ctx);
  assert.equal(ctx.response.data.aiConfigured, true); assert.deepEqual(ctx.response.data.plans, []); assert.equal(typeof ctx.response.data.planError, 'string');
}, {CRAMA_SUBSCRIPTION_PLANS: '[{"id":"unavailable","name":"Unavailable","providerId":"price_unavailable"}]'}));
