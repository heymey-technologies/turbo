# Pricing (net of Razorpay fees)

Owner: Kanakku (billing). Prices are a founder decision; this page is the analysis behind the proposed prices and the
record of what is seeded. Prices live in the `Product` table (Desk Finance, Admin, audited), seeded by
`infra/supabase/sql/014_seed_settings.sql` and, for a database built before 2 Dec 2026, by
`infra/supabase/sql/021_receipts_and_prices.sql` (which only changes a price that still has its old seed value).

## The facts behind the numbers

- **No GST.** HeyMey Technologies is under the ₹20 lakh threshold and has no GSTIN (founder, 2026-12-02). The old
  prices were "GST included", so 18% of every price was set aside as tax. That share now stays with HeyMey.
- **Razorpay fee.** About 2% of the payment, plus 18% GST on that fee: 2% x 1.18 = **2.36% of the price**. Razorpay
  deducts it at settlement. We never add it to the learner's price as a surcharge; the price shown is the price paid.
- **Target.** Keep at least the net HeyMey kept per sale under the old prices, and give the rest of the GST saving
  back to learners as a lower price. Old net = old price / 1.18 (tax out) - 2.36% of the old price (fee).
  Lowest new price that keeps it = old net / 0.9764. The new price is that, rounded **up** to a friendly rupee value
  ending in 9.
- **First single Pro users first.** 1-month Pro is the cheapest way in and is the card selected by default on the Pro
  screen. Longer plans are a quiet option; their "Best value" label is the only nudge, and it is true (lowest price
  per month). Auto-renew plans cost the same as the matching one-time plan.

## Proposed prices (all amounts in ₹)

| Product (ids) | Old price | Old net | Lowest price that keeps it | **New price** | Razorpay fee (2.36%) | **New net** | Net per month | Net change |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Pro, 1 month (`pro_1m`, `pro_sub_1m`) | 149 | 122.75 | 125.72 | **129** | 3.04 | **125.96** | 125.96 | +3.20 |
| Pro, 3 months (`pro_3m`, `pro_sub_3m`) | 399 | 328.72 | 336.66 | **339** | 8.00 | **331.00** | 110.33 | +2.28 |
| Pro, 12 months (`pro_12m`, `pro_sub_12m`) | 999 | 823.03 | 842.93 | **849** | 20.04 | **828.96** | 69.08 | +5.93 |
| Exam Pass (`exam_pass`) | 499 | 411.10 | 421.04 | **429** | 10.12 | **418.88** | n/a | +7.77 |
| 100 Sparks (`sparks_100`) | 29 | 23.89 | 24.47 | **29** | 0.68 | **28.32** | n/a | +4.42 |
| 300 Sparks (`sparks_300`) | 79 | 65.08 | 66.66 | **69** | 1.63 | **67.37** | n/a | +2.29 |
| 800 Sparks (`sparks_800`) | 199 | 163.95 | 167.91 | **169** | 3.99 | **165.01** | n/a | +1.06 |
| Extra tracks add-on (`track_addon_1m`, switched off) | 49 | 40.37 | 41.34 | **49** | 1.16 | **47.84** | 47.84 | +7.47 |

Every new net is at or above the old net, and every learner pays less than before (or the same, where the next
friendly price down would fall below target: 100 Sparks and the add-on stay at ₹29 and ₹49).

## What learners see

- 1 month ₹129, 3 months ₹339 (₹113 a month), 12 months ₹849 (₹71 a month).
- Under every price: "The price you see is what you pay. Nothing is added at checkout. You get a receipt by email and
  in the app." (setting `billing.price_note`).
- Refunds: the first Pro purchase within 7 days if fewer than 3 full mocks were started, and an unspent Sparks pack
  within 7 days, both from the app. See `/refunds`.

## Not decided here (founder)

- **GST threshold.** If yearly turnover approaches ₹20 lakh, GST registration comes first. Prices would then need 18%
  GST added on top or absorbed; revisit this table before that.
- **Institute seats** (`institutions.seat_price_paise`) are still 0 (online seat sales off) and not priced here.
- **Razorpay plan.** The 2.36% is the standard rate; a negotiated or UPI-specific rate changes the "fee" and "net"
  columns only, never the learner's price.
- **Existing auto-renew mandates** keep the amount the learner agreed to. A price change creates a new Razorpay plan for
  new subscriptions only (`docs/RAZORPAY_LIVE.md`, section 2).
