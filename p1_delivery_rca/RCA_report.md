# Root Cause Analysis: Late-delivery spike, Feb-Mar 2018

## Summary
Late deliveries rose from **6.5%** (Dec-Jan) to **16.6%** (Feb-Mar), peaking at **26.3%** in the week of 26 Feb 2018. The main cause was **slower carrier transit**. A **shorter delivery promise** made it worse by removing the safety margin. Sellers were not the cause.

## Impact
- 2,254 late orders out of 13,558. At the earlier rate there would have been about 880, so roughly **1,380 were extra**.
- Across the full dataset, late orders average **2.27 stars against 4.29** for on-time orders, and 62% of them get 1 or 2 stars (on time: 9%).

## Investigation
| Hypothesis | Evidence | Verdict |
|---|---|---|
| Payment approval slowed | 0.44 -> 0.38 days | Ruled out |
| Sellers shipped late | 3.21 -> 3.07 days | Ruled out |
| **Carrier transit slowed** | **11.0 -> 13.2 days**, back to 8.7 afterwards | **Main cause** |
| **Promise got shorter** | **27.5 -> 23.9 days** | **Contributing cause** |
| One region failed | All 16 states with 100+ orders got worse | Ruled out, though Rio de Janeiro was hit hardest |

**Why transit is the main cause:** in Apr-May the promise stayed short (23.9 days), but transit recovered and lateness fell to 5.5%. A short promise alone did not cause the problem.

**How much the promise mattered:** giving each order back the days its state lost would have cut late orders from 2,254 to 1,723, about 24% fewer.

**Where:** São Paulo, Rio de Janeiro and Minas Gerais made up 57% of the extra late orders. Rio had 13% of orders but 21% of the extra late ones.

## Recommendations
1. **Carrier review**, starting with Rio de Janeiro routes. Owner: logistics.
2. **Do not shorten promises while transit time is rising.** Check the trend first. Owner: operations.
3. **Weekly alert** when lateness passes 1.5x the average of the prior 8 weeks. Here it first flags the week of 5 Feb, three weeks before the peak. Track transit time too, because lateness is only known once an order is overdue or delivered.

## Data quality
1,359 orders show handover to the carrier before payment approval, and 23 show delivery before handover. These affect the averages for each leg slightly, and were kept and reported. 8 orders marked delivered have no delivery date and were excluded.

## What this data cannot prove
It has no carrier names, so it shows **where** the delay happened, not **why** the carriers slowed. That needs carrier data.
