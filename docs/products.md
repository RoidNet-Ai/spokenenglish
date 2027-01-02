# Products and prices — proposal, not records

**Status: proposal.** Nothing was created in Google Play, App Store Connect or
RevenueCat for this app. Musa's instruction on issue #73 at 12:41 on 2 January
2027 is that no product or price is created by the agent; the matrix below is
the deliverable, and the paywall reads whatever the store actually serves.

## The matrix

| Plan | Product id | Store | Trial | Renewal |
| --- | --- | --- | --- | --- |
| Weekly | `com.roidnet.spokenenglish.pro.weekly` | Play subscription, App Store auto-renewable | none | weekly |
| Monthly | `com.roidnet.spokenenglish.pro.monthly` | Play subscription, App Store auto-renewable | 3 days | monthly |
| Yearly | `com.roidnet.spokenenglish.pro.yearly` | Play subscription, App Store auto-renewable | 7 days | yearly |
| Lifetime | `com.roidnet.spokenenglish.pro.lifetime` | Play one-time product, App Store non-consumable | none | none |

RevenueCat: one project, one entitlement `pro` covering all four, offering
`default` with the four packages, offering `welcome` for the discounted pair.

Why these four and not one: the weekly plan is the trial-by-price option for a
learner who will not commit a year, the monthly is the standard, the yearly is
where the value sits, and lifetime is the one-off that the two biggest Arabic
competitors do not offer at all.

## Trial rules (order item 6)

- Yearly 7 days, monthly 3 days, lifetime and weekly none.
- A trial exists only if the store product carries an introductory offer. The
  app reads `introductoryPrice` from the store product and shows trial wording
  only when it is there; there is no hand-written "7 days free" anywhere in the
  code. `test/strings_test.dart` and the paywall path keep that honest.

## Prices

No price is written in the app. The paywall shows `storeProduct.priceString`,
which is the store's own string in the user's currency, and the same string on
Play and on the App Store for the same tier.

Proposed starting tiers, to be confirmed against the store's price tiers for
the launch countries (Turkey, Saudi Arabia, UAE, Egypt, and the US as the
reference market) at creation time:

| Plan | Proposed anchor (US) | Reasoning |
| --- | --- | --- |
| Weekly | $2.99 | below the coffee-per-week mental price; the plan that converts the undecided |
| Monthly | $7.99 | under the $9.99 line most language apps use |
| Yearly | $39.99 | about 42% below twelve months at the monthly price |
| Lifetime | $79.99 | two years of yearly, the usual multiple for a one-off |

These numbers are a proposal from the competitor set, not a price. Changing a
tier later is a store action, and per the same instruction it is Musa's.

## What is blocked on him

1. Create the app records in Play Console and App Store Connect.
2. Create the four products with the ids above, the two trials, and the prices.
3. Add `com.roidnet.spokenenglish` to the AdMob account and give the five unit
   ids (banner, interstitial, app-open, native, rewarded).
4. Send the RevenueCat public SDK keys (`goog_`, `appl_`) as build secrets.
