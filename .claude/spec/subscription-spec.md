# Premium Subscription (Ad-Free) — Spec Summary

**Platforms:** iOS, Android, Web
**Billing:** App Store (iOS), Google Play (Android), Stripe (Web)
**Plans:** Monthly & Yearly, both with 1-day free trial

---

## Overview

Users pay a monthly or yearly fee to remove ads. Subscribers see zero ads anywhere; non-subscribers see ads as today. Entitlement is account-scoped, so a user is ad-free on every signed-in device.

**Goals:** low-friction ad removal, two billing options with yearly discount, free trial, reliable ad-toggle across platforms, graceful handling of cancellations and refunds.


---

## Requirements

### Functional

- **Plans & pricing:** Monthly and Yearly tiers; yearly discounted vs 12× monthly; prices sourced from platform storefronts; 1-day free trial for first-time subscribers.
- **Purchase:** native flows on mobile (StoreKit / Play Billing), Stripe on web; entitlement active within 5s on purchasing device, 60s on other devices.
- **Ads:** entitled users get no ad units rendered and no ad SDK requests fired; ads resume within one session after expiry/revocation.
- **Account:** entitlement tied to account; users can view plan, renewal date, and cancel from inside the app/web.
- **Renewals & refunds:** auto-renew unless cancelled; cancelled users keep access until period end; refunds follow each platform's policy and revoke entitlement within 60s of webhook.

### Non-Functional

- Entitlement check < 500ms (p95).
- 1-day offline tolerance via cached entitlement.
- No raw card data on our servers.
- Idempotent webhook handlers.
- Localized paywall and management screens.
- Full audit log of subscription state changes.

---

## Constraints

### Platform / Policy

- iOS purchases must use Apple IAP; Android via Play Billing if installed from Play Store.
- Mobile pricing must use storefront tier values.
- Apple/Google take 15–30%; web via Stripe avoids this but cannot be advertised inside the iOS app.
- Free-trial eligibility tracked independently per platform — a user could theoretically get a trial on each.

### Technical

- Backend is source of truth for entitlement; clients never decide ad-free status from a local receipt.
- Use firebase if needed anywhere.
- One account = at most one active subscription across all storefronts.
- Each platform's webhooks (Apple ASSN v2, Google RTDN, Stripe) need platform-specific verification.

### Business

- Price changes for existing subs must follow each platform's consent flow.
- Refunds for App Store / Play Store are issued by the platform; we react to notifications.

---

## Pricing & Trial

| Plan    | Billing                 | Trial   | Notes                                         |
|---------|-------------------------|---------|-----------------------------------------------|
| Monthly | Every 30 days           | 1 days  | Baseline pricing                              |
| Yearly  | Every 365 days          | 1 days  | Target ~10-15% discount vs 12× monthly        |

**Trial rules:** only for never-subscribed users on that platform; fully entitled during trial; charged at trial end unless cancelled; cancelling during trial keeps access until trial ends.

---

## Key User Flows

- **Subscribe:** paywall → pick plan → native/Stripe checkout → webhook → entitlement set → ads disappear.
- **Cancel:** opens platform management UI (mobile) or in-app cancel (web); keeps ad-free until period end.
- **Refund:** approved by platform → refund webhook → entitlement revoked → ads return next session.

---

## Edge Cases (highlights)

### Billing
- Payment fails on renewal → grace period, distinguish "in grace" vs "expired".
- Webhook delayed/lost → reconcile via receipt re-verification on app launch.
- Charged but no entitlement → "Restore Purchase" re-verifies receipt.
- Duplicate webhooks → dedupe by transaction ID + event type.
- Refund after auto-renew → revoke current period only.

### Multi-Device & Multi-Platform
- Subscribe iOS → must show as ad-free on Android/Web for same account.
- Accidental double-subscribe across platforms → surface banner, don't auto-cancel.
- Sign-out → ads return for signed-out state.
- iOS Family Sharing → disabled in v1.

### Trial & Eligibility
- Cancel-and-resubscribe → no second trial on same platform.
- Trial on iOS then Stripe sub on web → may get a second trial on Stripe; log it.
- Refund during trial → cancel trial immediately.

### Account & Identity
- Anonymous iOS purchase → bind to next signed-in account.
- Account deletion → warn user; platform subscription continues until cancelled there.
- One storefront ID linked to multiple app accounts → bind to first claimant, reject rest.

### Ads & Display
- Entitlement check fails offline → trust cached entitlement.
- Cache > 7 days old → fall back to ads, suppress aggressive formats.
- Mid-session subscribe → tear down ad SDK for remainder of session.

### Adversarial
- Client tampering → server-side ad-decisioning ignores client claims.
- Clock skew → compute expiry from server time.
- Receipt forgery → always verify with platform server endpoints.

---

## Open Questions

- Final price points per market?
- Win-back offer for cancellers?
- Family Sharing at launch or later?
- "Pause subscription" option, or only cancel?
- Policy for refund requests sent to our support for App/Play Store purchases?

---

## Acceptance Criteria

- New user can subscribe on iOS, Android, and Web with 7-day trial.
- Same account is ad-free on all signed-in devices within 60 seconds of purchase.
- Cancellation keeps access until period end; ads return next session.
- Refund webhook from any platform revokes entitlement within 60 seconds.
- Restore Purchase recovers entitlement after reinstall or sign-out.
- Entitlement stays correct for 1 days offline.
- Ad SDKs fire no ad requests for entitled users (verifiable in network logs).
