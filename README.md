# CRAMA

Boutique Business Operating System by Ghosh Dynamics Pvt Ltd. Project 45 targets a commercial MVP on January 18, 2027.

Flutter clients share an editorial interface and business workflow implementation across Windows, macOS, iOS, Android, and web. Native release validation and signing remain separate platform tasks.

## Current functional slice

- Create and search customers; open their profiles and commission history.
- Start an order from Dashboard, Orders, or the AI action sheet.
- Choose a customer and garment; enter or load previous measurements.
- Review quoted price, received deposit, delivery date, and notes.
- Save/resume/delete unfinished drafts; confirm before discarding unsaved changes.
- Create an order, search/filter orders, and open order details.
- Record payments already received and move orders through validated statuses.
- Dashboard totals and customer balances derive from order records.
- Create/edit/archive materials and suppliers; filter by stock status, supplier and reference.
- Record stock receipts, unreserved usage/write-offs, order reservations, releases and consumption of reserved stock. Quantities use integer thousandths; transactions reject negative available stock and duplicate movements.
- View current allocations per order and paginated stock history on demand (25 records per page).
- Owners can maintain the shared legal business profile, contact details and tax identifier.
- Search customers, orders, materials and suppliers from cached workspace records.
- View period-filtered order reports, stage counts, overdue orders and low-stock counts; copy a spreadsheet-safe CSV report. Currency filters keep unlike monetary units separate.
- Maintain employee records and daily/half-day/absence/paid-or-unpaid-leave attendance. Preview and issue payroll for completed months, record externally paid payroll, and void unpaid payroll with an audit reason. Issuance locks the underlying attendance; corrections require voiding the unpaid payroll first.
- Record and void incurred expenses with receipts/payment references and CSV copying.
- Issue one numbered invoice per order using immutable seller/customer/tax snapshots. Export, print and share invoice, payslip and credit-note PDFs on the supported Flutter targets.
- Record credit notes and refunds already paid outside CRAMA, with bounded cumulative credit/refund totals and preserved original order values.
- Select a supported country, currency, time zone, invoice prefix and user-configured inclusive tax rate. Changes apply to future records; historical orders, material costs and pay rates retain their currency.
- Invite verified-email users with expiring, email-bound invitation codes; manage staff/manager access and switch between studios. Employee records are separate from sign-in permissions.

Money is stored in integer minor units for the supported two-decimal currencies. Existing USD records stay USD when new-record currency changes. No exchange rates or automatic conversions are applied. Order quotes are tax-inclusive when tax is configured; issuing an invoice splits the agreed total without increasing its balance. Tax rates, payroll additions/deductions and paid-leave entries are user-configured; statutory tax filing and automatic statutory payroll deductions are not implemented. Recording an external payment/refund does not transfer money.

The default app connects to CRAMA’s separate Firebase project, `avasarams-d8ad2` (display name **Crama**). To run an explicitly labeled **session-only demo workspace**, pass `--dart-define=CRAMA_DEMO_MODE=true`. Restarting or refreshing clears that demo data. Demo mode is not a persistent business database.

## Shared Firebase backend

The authenticated HTTPS API in `backend/` uses Firebase Authentication and Firestore. All platforms use the same Dart HTTP client. This avoids depending on Firebase's native Windows SDK, which Firebase currently documents for development rather than production.

CRAMA uses its own Firebase project, `avasarams-d8ad2`, with separate Authentication, functions, quotas and Firestore access rules. The old Avasarams Android and iOS app registrations were removed at the user's request. The existing Cloud Billing account is reused; project resources and identities are separate from UniNest. The named Firestore database **crama** is in `asia-south1`, with deletion protection enabled. Within that database, the API uses only these namespaces:

- `crama_v1_workspaces/{workspaceId}` and its customers, orders, drafts, members, audit and payment subcollections.
- `crama_v1_users/{uid}/memberships/{workspaceId}`.

The API verifies Firebase identity tokens and workspace membership. Server transactions allocate order numbers, submit drafts once, record payments once, prevent overpayments, update measurements, and maintain an audit trail. While visible, a second device checks for changes once a minute and refreshes immediately when the app returns to the foreground. Hidden/minimized apps pause polling, and failed refreshes back off up to ten minutes. Snapshots include only collections whose version changed; unchanged checks return HTTP 304. Existing clients without collection versions still receive full snapshots. Writes require a network connection; failed writes are not presented as saved.

Authentication supports email/password sign-in, account creation, email verification, password reset, token refresh and sign-out. Password reset displays a persistent success confirmation and disables resending for 60 seconds after a successful request; in-flight clicks are also ignored. Sessions are held in memory; users sign in again after reopening the app. Secure persisted sessions are a separate release requirement.

### Deployment status

The authenticated CRAMA API is deployed in `asia-south1` in `avasarams-d8ad2`. Its named database denies all direct client access. Billing was linked to the existing account with the user's approval.

CRAMA was migrated out of UniNest on December 4, 2026. Its old API has been retired. All three existing workspace/member documents were copied and verified against the source; the owner identity was imported without copying a password. The source CRAMA database is retained as a protected backup, and UniNest's three original app registrations, users, default database, rules, hosting, storage and 18 original functions remain unchanged. Only the obsolete CRAMA web registration and API were retired from UniNest. Migrated CRAMA identities retain their UID and email verification status; passwords are not copied. Existing CRAMA users must use **Forgot password** in the new sign-in screen to set an independent password.

Deployment configuration:

1. Register a dedicated CRAMA Firebase web client and obtain its public Firebase API key. Do not put service-account credentials in Flutter.
2. Enable Firebase Authentication's Email/Password provider and configure verification/reset email templates.
3. Deploy access rules only to the named CRAMA database; keep UniNest's default database rules outside this deployment:

   ```sh
   firebase deploy --config firebase.crama.json --only firestore:crama --project avasarams-d8ad2
   ```
4. Deploy only CRAMA's functions codebase:

   ```sh
   firebase deploy --config firebase.crama.json --only functions:crama --project avasarams-d8ad2
   ```

5. Start Flutter with the deployed API URL and public API key:

   ```sh
   flutter run -d chrome --web-port 4545 \
     --dart-define=CRAMA_API_URL=https://asia-south1-avasarams-d8ad2.cloudfunctions.net/cramaApi \
     --dart-define=FIREBASE_API_KEY=YOUR_PUBLIC_FIREBASE_API_KEY
   ```

Public client defaults are in `lib/core/data/firebase_project_config.dart`; the defines override them for another environment. The same defines work with Flutter's Windows, macOS, Android and iOS targets. Android release networking permission and macOS outgoing-network entitlements are included. Only HTTPS endpoints are accepted in release builds.

`firebase.crama.json` is a dedicated configuration targeting only CRAMA's codebase and named database. Its `backend/firestore.rules` file denies all direct client access. Never deploy this file to UniNest's default database. Always pass the explicit CRAMA project ID above when deploying.

## Firebase cost controls

- Sync checks drop from six per minute to one per minute per visible client (about 83% fewer scheduled checks). Background clients stop polling, then refresh on return.
- Unchanged snapshots read membership and workspace revision only. Changed snapshots read only changed collections and avoid a duplicate workspace read. Initial sign-in still loads current customers, orders, drafts, material summaries and suppliers; large workspaces will need pagination/incremental record sync.
- Cached data is shared across screens in the same session. Unchanged checks do not rebuild the workspace UI. Authorization/revocation checks remain in place on every API request.
- Duplicate order/customer/payment requests retain idempotency. Deleting an already-removed draft skips revision writes.
- The API scales to zero with `minInstances: 0` and uses `maxInstances: 2`. Existing deployment artifacts have a 30-day cleanup policy. An instance limit is not a total spending cap.
- A monthly budget amount is still required before configuring CRAMA-only billing alerts. Alerts do not cap spending. Do not change UniNest's billing alerts or disable its shared billing account.

## Verification

```sh
flutter analyze --no-pub
flutter test --no-pub
node --test backend/test/domain.test.js
```

Backend integration tests require Node 22+, Java 21+, and Firebase CLI. Native PDF/hosted-link plugins additionally require CocoaPods for Apple builds:

```sh
npm ci --prefix backend --ignore-scripts
firebase emulators:exec --config firebase.crama.json \
  --only auth,firestore,functions --project demo-crama \
  'node --test backend/test/domain.test.js backend/test/operations.test.js backend/test/finance.test.js backend/test/emulator.integration.js backend/test/finance.integration.js'
```

The integration test uses an isolated `demo-crama` emulator project. It covers authorization, cross-workspace access denial, order idempotency, transactional payment limits, duplicate payment retries, shared reads and direct Firestore access denial.

Layout tests cover every registered route, remaining prototype screens and order steps on mobile, tablet and desktop. Optional rendered previews are written under ignored `build/design-preview/`:

```sh
flutter test --no-pub --dart-define=CRAMA_CAPTURE=true
```

## Payment, subscription and AI integration status

The application now has server-side adapters for Stripe and Razorpay hosted collection/subscriptions and OpenAI, Gemini API and Google Vertex AI Copilot. These adapters are tested against mocked providers in isolated Firebase emulators. **The user selected Razorpay and has not yet decided subscription prices. Payment/subscription collection is not activated: merchant credentials, approved provider plan prices and a signed webhook endpoint are still required. The user chose to keep AI unconfigured. No AI provider is active.** No provider or paid AI API is enabled merely by deploying this code.

Payment amounts and currencies come from saved orders, never from client-provided totals. An active checkout holds the order against manual collection, credits and cancellation. Duplicate receipts cannot add money twice. Signed raw-body webhooks are verified, provider state is fetched for reconciliation, and subscription state does not trust browser return parameters. Definite provider rejections release holds; uncertain network outcomes retain them until the same request can be reconciled. Provider email/SMS notifications are disabled when creating links/invitations; the user chooses how to share them.

Subscription plans are fetched from configured, approved provider price IDs; this app does not invent subscription prices. Subscription entitlement enforcement is staged behind `CRAMA_REQUIRE_SUBSCRIPTION=true` and remains **off** until the merchant configuration is ready. When enabled, the server blocks operational writes for inactive subscriptions, while read/export and billing-management routes stay available. Browser-side entitlement fields cannot activate access.

AI is read-only, has no tools, and receives only the typed question plus aggregate customer/order/material counts. It does not automatically send customer contact details, measurements or salaries. Requests have a 600-token output cap, daily studio/project limits and a short cooldown. Retries reuse their original request and cached answer. Failed attempts still consume a reserved usage slot. No API key is bundled in Flutter.

### Secure activation

1. Choose the merchant provider and approve its actual plans/prices. Copy `backend/.env.example` to the ignored `backend/.env.avasarams-d8ad2`; put **non-secret** provider/model settings there. Test and live merchant keys must match `CRAMA_PAYMENT_MODE`.
2. Set required keys with the Firebase CLI's interactive secret input, always targeting `--project avasarams-d8ad2`:

   ```sh
   firebase functions:secrets:set CRAMA_PAYMENT_API_KEY --project avasarams-d8ad2
   firebase functions:secrets:set CRAMA_PAYMENT_WEBHOOK_SECRET --project avasarams-d8ad2
   # Only for OpenAI or the Gemini API (Vertex uses server-side Google credentials):
   firebase functions:secrets:set CRAMA_AI_API_KEY --project avasarams-d8ad2
   ```

3. Configure the merchant callback as `https://asia-south1-avasarams-d8ad2.cloudfunctions.net/cramaApi/webhooks/stripe` or `/webhooks/razorpay`. Use its endpoint signing secret above. Stripe events: `checkout.session.completed`, `checkout.session.async_payment_succeeded`, `checkout.session.expired` and `customer.subscription.created/updated/deleted`. Razorpay events: payment-link paid/cancelled/expired and subscription lifecycle events. Keep legacy provider price IDs available while their subscriptions remain active.
4. AI is intentionally unconfigured at the user's request. Future provider/model activation needs a new explicit request. Proposed Vertex activation uses the existing CRAMA project with Gemini 3.5 Flash-Lite, **5 requests/studio/day, 20 requests/project/day**, and the existing output cap. Vertex needs its project API enabled and the runtime service identity authorized; it does not need a client API key. This paid activation was blocked by automatic approval review until the provider is explicitly approved.
5. Deploy only CRAMA's named database/indexes and functions:

   ```sh
   firebase deploy --config firebase.crama.json --only firestore:crama,functions:crama --project avasarams-d8ad2
   ```

6. Run provider sandbox checkout, webhook replay, cancellation and failed-payment acceptance checks before enabling live merchant keys. No test uses real card details or sends real money.

## Remaining release work and external requirements

This is not yet a signed, fully operated commercial release. Merchant onboarding/credentials and approved subscription pricing are external requirements. The user explicitly deferred AI activation. Tax configuration is a generic inclusive-tax calculation, not jurisdiction-specific filing automation; payroll uses reviewed attendance and manual approved additions/deductions, not automatic statutory compliance. Windows native build verification requires a Windows host. Secure persisted sign-in, production backups/monitoring, large-workspace pagination, branches and automated procurement remain separate release work.

## Garment master and fabric estimates

**More → Garment Master & Fabric Estimates** contains the supplied 63 Indian garment/set templates alongside the original six garments. Owners can customise/duplicate/deactivate templates and set stitching charges. New Order supports component-specific measurements, design options and separate main-fabric, lining, net, cancan, interfacing and border/lace estimates. Inputs and garment/component snapshots are retained with drafts/orders. Estimation runs locally and never reserves or deducts stock. Read the [planning rules, examples and limitations](docs/garment-fabric-planning.md) before production purchasing.

The measurement screens now share an interactive body map: hover highlights the corresponding area in red; desktop clicks focus the linked field, while phone/tablet taps open a validated measurement editor. Live labels, completion tracking, front/back views and set-component selection use the existing measurement controllers and inch/cm conversion. Fabric dimensions use a separate drape illustration.
