import {ApiError} from './domain.js';
export function entitlementState(studio, required) {
  const subscription = studio.subscription;
  return {subscriptionRequired: required, canWrite: !required || (subscription?.entitled === true && ['active', 'trialing'].includes(subscription.status))};
}
export function enforceEntitlement(studio, required, providerConfigured) {
  if (!required) return;
  if (!providerConfigured) throw new ApiError(503, 'Subscription enforcement requires a configured payment provider.');
  if (!entitlementState(studio, required).canWrite) throw new ApiError(403, 'This studio is read-only until its subscription is active. Open Studio subscription to continue.');
}
