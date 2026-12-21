import {createHmac, timingSafeEqual, createHash} from 'node:crypto';
import {ApiError} from './domain.js';
export function verifyWebhook(provider, raw, headers, secret, now = Date.now()) {
  if (!secret || !Buffer.isBuffer(raw)) return false;
  let provided, expected;
  if (provider === 'stripe') {
    const parts = String(headers['stripe-signature'] ?? '').split(',').map(v => v.split('='));
    const timestamp = parts.find(([k]) => k === 't')?.[1];
    if (!timestamp || !/^\d+$/.test(timestamp) || Math.abs(now / 1000 - Number(timestamp)) > 300) return false;
    expected = createHmac('sha256', secret).update(`${timestamp}.`).update(raw).digest();
    return parts.filter(([k]) => k === 'v1').some(([, signature]) => { if (!/^[a-fA-F0-9]{64}$/.test(signature ?? '')) return false; return timingSafeEqual(Buffer.from(signature, 'hex'), expected); });
  }
  if (provider === 'razorpay') {
    provided = String(headers['x-razorpay-signature'] ?? '');
    if (!/^[a-fA-F0-9]{64}$/.test(provided)) return false;
    expected = createHmac('sha256', secret).update(raw).digest();
    return timingSafeEqual(Buffer.from(provided, 'hex'), expected);
  }
  return false;
}
export function paymentConfig(env = process.env) {
  const provider = env.CRAMA_PAYMENT_PROVIDER;
  let returnUrl;
  try { const url = new URL(env.CRAMA_APP_RETURN_URL); if (url.protocol === 'https:' || (env.CRAMA_PAYMENT_MODE !== 'live' && url.protocol === 'http:' && ['localhost', '127.0.0.1'].includes(url.hostname))) returnUrl = url.toString(); } catch { /* Unconfigured. */ }
  let plans = [];
  try {
    const input = JSON.parse(env.CRAMA_SUBSCRIPTION_PLANS ?? '[]');
    if (Array.isArray(input)) plans = input.filter(p => (provider !== 'razorpay' || (Number.isInteger(p.cycles) && p.cycles >= 1 && p.cycles <= 120)) && p && typeof p.id === 'string' && /^[A-Za-z0-9_-]{1,40}$/.test(p.id) && typeof p.providerId === 'string' && /^[A-Za-z0-9_-]{1,100}$/.test(p.providerId) && typeof p.name === 'string' && p.name.length <= 100);
  } catch { /* Unconfigured. */ }
  const mode = env.CRAMA_PAYMENT_MODE === 'live' ? 'live' : 'test';
  const matchesMode = provider === 'stripe' ? new RegExp(`^(sk|rk)_${mode}_`).test(env.CRAMA_PAYMENT_API_KEY ?? '') : new RegExp(`^rzp_${mode}_`).test(env.CRAMA_PAYMENT_KEY_ID ?? '');
  const configured = matchesMode && ['stripe', 'razorpay'].includes(provider) && Boolean(env.CRAMA_PAYMENT_API_KEY && env.CRAMA_PAYMENT_WEBHOOK_SECRET && returnUrl && (provider !== 'razorpay' || env.CRAMA_PAYMENT_KEY_ID));
  return {provider, configured, returnUrl, plans, key: env.CRAMA_PAYMENT_API_KEY, keyId: env.CRAMA_PAYMENT_KEY_ID, webhookSecret: env.CRAMA_PAYMENT_WEBHOOK_SECRET, mode: env.CRAMA_PAYMENT_MODE === 'live' ? 'live' : 'test'};
}
export class PaymentProvider {
  constructor(config, fetcher = fetch) { this.config = config; this.fetch = fetcher; }
  async request(method, path, body, key) {
    const c = this.config, stripe = c.provider === 'stripe';
    const url = `${stripe ? 'https://api.stripe.com/v1' : 'https://api.razorpay.com/v1'}${path}`;
    const headers = {Authorization: stripe ? `Bearer ${c.key}` : `Basic ${Buffer.from(`${c.keyId}:${c.key}`).toString('base64')}`};
    let payload;
    if (body !== undefined) {
      headers['Content-Type'] = stripe ? 'application/x-www-form-urlencoded' : 'application/json';
      payload = stripe ? new URLSearchParams(Object.entries(body).filter(([,v]) => v != null).map(([k,v]) => [k, String(v)])).toString() : JSON.stringify(body);
    }
    if (stripe && key) headers['Idempotency-Key'] = key;
    let result;
    try { result = await this.fetch(url, {method, headers, body: payload, signal: AbortSignal.timeout(20000)}); }
    catch { throw new ApiError(503, 'The provider response is uncertain. Retry this same request; do not create another payment.'); }
    const data = await result.json();
    if (!result.ok) { const error = new ApiError(502, 'The payment provider could not complete this request. Check its dashboard before retrying.'); error.providerRejected = result.status >= 400 && result.status < 500 && ![409, 429].includes(result.status); throw error; }
    return data;
  }
  reference(job) { return createHash('sha256').update(`${job.workspaceId}/${job.id}`).digest('hex').slice(0, 40); }
  async createCheckout(job, isNew) {
    const c = this.config, metadata = {workspaceId: job.workspaceId, orderId: job.orderId ?? '', requestId: job.id, planId: job.planId ?? ''};
    const key = `crama_${this.reference(job)}`;
    if (c.provider === 'stripe') {
      const body = {mode: job.kind === 'subscription' ? 'subscription' : 'payment', success_url: c.returnUrl, cancel_url: c.returnUrl, 'metadata[workspaceId]': job.workspaceId, 'metadata[requestId]': job.id, 'metadata[orderId]': job.orderId ?? '', 'metadata[planId]': job.planId ?? '', 'line_items[0][quantity]': 1};
      if (job.kind === 'subscription') {
        body['line_items[0][price]'] = job.providerPlanId;
        body['subscription_data[metadata][workspaceId]'] = job.workspaceId;
        body['subscription_data[metadata][requestId]'] = job.id;
        body['subscription_data[metadata][planId]'] = job.planId;
      } else {
        body['line_items[0][price_data][currency]'] = job.currency.toLowerCase();
        body['line_items[0][price_data][unit_amount]'] = job.amountCents;
        body['line_items[0][price_data][product_data][name]'] = `CRAMA order ${job.orderId}`;
        body['payment_method_types[0]'] = 'card';
      }
      const data = await this.request('POST', '/checkout/sessions', body, key);
      return {providerId: data.id, url: data.url};
    }
    if (!isNew) {
      if (job.kind === 'payment') {
        const listed = await this.request('GET', `/payment_links?reference_id=${this.reference(job)}`);
        const found = listed.payment_links?.find(p => p.reference_id === this.reference(job));
        if (found) return {providerId: found.id, url: found.short_url};
      } else {
        const from = Math.floor(Date.parse(job.createdAt) / 1000) - 5;
        const listed = await this.request('GET', `/subscriptions?count=100&from=${from}`);
        const found = listed.items?.find(p => p.notes?.workspaceId === job.workspaceId && p.notes?.requestId === job.id);
        if (found) return {providerId: found.id, url: found.short_url};
      }
      throw new ApiError(409, 'This provider request is still unresolved. Check its dashboard and retry the same request later.');
    }
    if (job.kind === 'subscription') {
      const data = await this.request('POST', '/subscriptions', {plan_id: job.providerPlanId, total_count: job.cycles, quantity: 1, customer_notify: 0, notes: metadata});
      return {providerId: data.id, url: data.short_url};
    }
    const data = await this.request('POST', '/payment_links', {amount: job.amountCents, currency: job.currency, accept_partial: false, reference_id: this.reference(job), description: `CRAMA order ${job.orderId}`, notify: {sms: false, email: false}, reminder_enable: false, notes: metadata, expire_by: Math.floor(Date.now() / 1000) + 86400});
    return {providerId: data.id, url: data.short_url};
  }
  async cancelPayment(job) {
    if (this.config.provider === 'stripe') {
      const session = await this.request('GET', `/checkout/sessions/${job.providerId}`);
      if (session.status === 'complete') throw new ApiError(409, 'This checkout completed. Wait for its payment confirmation.');
      if (session.status !== 'expired') await this.request('POST', `/checkout/sessions/${job.providerId}/expire`, {});
    } else {
      const link = await this.request('GET', `/payment_links/${job.providerId}`);
      if (link.status === 'paid') throw new ApiError(409, 'This link was paid. Wait for confirmation.');
      if (!['cancelled', 'expired'].includes(link.status)) await this.request('POST', `/payment_links/${job.providerId}/cancel`, {});
    }
  }
  async cancelPendingSubscription(job) {
    if (this.config.provider === 'stripe') return this.cancelPayment(job);
    const current = await this.subscription(job.providerId);
    if (current.status === 'active') throw new ApiError(409, 'This subscription is active. Cancel its renewal instead.');
    if (current.status !== 'cancelled') await this.request('POST', `/subscriptions/${job.providerId}/cancel`, {cancel_at_cycle_end: 0});
  }
  async planDetails(plan) {
    const p = await this.request('GET', this.config.provider === 'stripe' ? `/prices/${plan.providerId}` : `/plans/${plan.providerId}`);
    const recurring = this.config.provider === 'stripe' ? p.recurring : p;
    if ((this.config.provider === 'stripe' && (!p.recurring || p.active === false)) || (this.config.provider === 'razorpay' && !p.period)) throw new ApiError(503, 'Configure an active recurring price for this plan.');
    return {id: plan.id, name: plan.name, amountCents: this.config.provider === 'stripe' ? p.unit_amount : p.item?.amount, currency: (this.config.provider === 'stripe' ? p.currency : p.item?.currency)?.toUpperCase(), interval: this.config.provider === 'stripe' ? recurring?.interval : p.period, intervalCount: this.config.provider === 'stripe' ? recurring?.interval_count : p.interval, cycles: plan.cycles};
  }
  async subscription(id) { return this.request('GET', `/subscriptions/${id}`); }
  async cancelSubscription(id) {
    if (this.config.provider === 'stripe') return this.request('POST', `/subscriptions/${id}`, {cancel_at_period_end: true}, `crama_cancel_${id}`);
    return this.request('POST', `/subscriptions/${id}/cancel`, {cancel_at_cycle_end: 1});
  }
  async portal(customerId) { return this.request('POST', '/billing_portal/sessions', {customer: customerId, return_url: this.config.returnUrl}); }
}
