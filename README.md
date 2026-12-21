# Maven Fuzzy Factory — E-Commerce Funnel & Channel Analytics

Data Analyst portfolio project by **Kevin Ahmad Revaldi** (S1 Informatics Engineering, ITATS — GPA 3.68/4.00).

Dataset: [Toy Store E-Commerce Database](https://mavenanalytics.io/data-playground/toy-store-e-commerce-database) from Maven Analytics Data Playground (Public Domain). 472,871 website sessions, 1,188,124 pageviews, 32,313 orders (Mar 2012 – Mar 2015), 6 tables, 36 fields.

Tools: SQL (SQLite) for analysis, CSV result sets in `results/`, HTML dashboard in `dashboard/`. Every number below is reproducible from the queries in `sql/`.

## Findings

### 1. The funnel leaks most before the product page (`sql/01_funnel_conversion.sql`)
Overall session-to-order conversion is **6.83%** (32,313 orders / 472,871 sessions). Step conversions:

| Step | Sessions | Step conversion |
|---|---|---|
| Sessions | 472,871 | — |
| Saw /products | 261,231 | 55.2% |
| Saw Mr. Fuzzy page | 162,525 | 62.2% |
| Saw /cart | 94,953 | 58.4% |
| Saw /shipping | 64,484 | 67.9% |
| Saw /billing | 52,058 | 80.7% |
| Ordered | 32,313 | 62.1% |

The single biggest drop is **Sessions → Products (211,640 sessions lost)** — nearly half of all traffic never reaches a product listing. The second leak is **Billing → Order (37.9% abandon at the final step)**.

### 2. Desktop search pays; mobile and social pilot do not (`sql/02_channel_performance.sql`)
- **gsearch nonbrand desktop** is the revenue engine: 195,155 sessions, 8.22% conversion, **$956,017 revenue** ($4.90/session).
- **Brand search converts best** (gsearch brand desktop 10.54%, $6.36/session) — brand defense is cheap and effective.
- **Mobile converts at roughly one-third of desktop** across every channel (gsearch nonbrand: 3.18% vs 8.22%) — a mobile UX problem, not a traffic problem.
- **socialbook pilot (mobile) is the worst paid channel**: 0.83% conversion, $0.57/session — candidate for budget cut or rebuild.

### 3. The new landing page wins decisively (`sql/03_landing_page_ab_test.sql`)
gsearch nonbrand A/B test: `/lander-1` converted at **4.39%** vs `/home` at **2.93%** — a **+49.9% relative lift** (two-proportion z = 7.33, p < 0.001). On the test's 38,106 lander sessions alone that is ≈ **558 incremental orders**. Recommendation: roll `/lander-1` out to 100% of nonbrand search traffic.

### 4. Mr. Fuzzy carries revenue; Sugar Panda carries refunds (`sql/04_product_margin_refunds.sql`)
- **The Original Mr. Fuzzy**: $1,211,058 revenue (62% of item revenue), 61.0% margin, but a **5.11% refund rate** ($61,838 refunded).
- **The Birthday Sugar Panda**: highest margin (68.5%) but the worst refund rate (**6.04%**) — quality/expectation issue worth investigating before scaling ads.
- **The Hudson River Mini Bear** is a cross-sell product: 4,437 of 5,018 items sold as add-ons, lowest refund rate (1.28%), 68.4% margin — the ideal bundle candidate.

### 5. Growth is acquisition-led; repeat buyers are rare but valuable (`sql/05_cohort_repeat_purchase.sql`)
Only **1.9% of customers (591 of 31,696) ever buy twice**, yet a repeat buyer is worth **$125.81** vs $59.93 for a one-time buyer (2.1×). Monthly revenue grew from $2,999 (Mar 2012) to a $50k+ run-rate by 2014–2015, driven by new-customer acquisition — a retention programme (email/post-purchase) is the clearest untapped lever.

## Recommendations
1. Fix the top of funnel: get more sessions to a product page (navigation, search, category landing pages) — the largest absolute loss.
2. Roll out `/lander-1` fully; reallocate socialbook pilot budget to gsearch nonbrand desktop and brand defense.
3. Treat mobile as a separate conversion problem: audit mobile product/cart/checkout UX before buying more mobile traffic.
4. Investigate Sugar Panda and Mr. Fuzzy refund drivers (product page expectations, quality) before scaling their ad spend.
5. Launch a repeat-purchase programme targeting the 98.1% one-time buyers; even a 1-point lift in repeat rate is worth ≈ $20k+ at current customer value.

## Repository layout
- `sql/` — one query file per business question, commented with the question it answers
- `results/` — CSV output of every query
- `dashboard/` — visual dashboard (HTML, open in any browser)
- `data/` — raw downloads and the SQLite database built from them

## Reproduce
```bash
python3 build_db.py   # loads data/toy-store/*.csv into data/toy-store.db
# then run any file in sql/ against data/toy-store.db
```
