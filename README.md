# Insurance-analytics-project

## 1. Ask (Business Question)
Diving into the P&C insurance industry—specifically French Motor Third-Party Liability ('freMTPL2') auto claims—to determine **which customer or policy groups drive the highest claim costs**, and whether those costs are driven by **claim frequency** (how often policyholders file claims) or **claim severity** (how expensive individual claims are).

## 2. Prepare (Data Source)
* **Dataset:** French Motor Third-Party Liability ('freMTPL2') dataset (two relational tables: 'Policy' and 'Claims').
* **Tools Used:** Google BigQuery (SQL data cleaning & aggregation) and Google Sheets (data visualization).

---

## 3. Process (Data Cleaning in BigQuery — `cleaning.sql`)
Using BigQuery SQL ('cleaning.sql'), I merged and cleaned the raw 'Policy' and 'Claims' tables into a single analysis-ready table:
* **Aggregated claim totals:** Summed 'ClaimAmount' per policy ID ('IDpol') before joining so policies with multiple claims were accurately captured without duplicating policy exposure.
* **Handled missing values:** Used 'COALESCE()' to replace 'NULL' claim counts and claim amounts with '0' for policies with no claims.
* **Capped exposure & filtered invalid records:** Applied 'LEAST(Exposure, 1.0)' to cap policy exposure at 1 year and filtered out invalid policies where 'Exposure <= 0'.
* **Created driver age brackets:** Grouped 'DrivAge' into four segments ('18-24', '25-39', '40-59', and '60+') using a 'CASE' statement.

---

## 4. Analyze & Share (Key Findings & Files)

### A. Claim Severity vs. Frequency by Area ('Severity vs frequency - Severity_VS_Frequency.csv')
* **Highest overall cost ('pure_premium'):** **Area B** leads with a pure premium of **$206.36** despite having a relatively low claim frequency (**0.0884**), because its average claim severity is dramatically higher (**$2,335.26**) than every other region.
* **High frequency vs. low severity:** **Area F** has the highest claim frequency (**0.1392**) but the lowest average severity (**$1,042.98**), resulting in a moderate pure premium of **$145.17**. **Area E** sits second in pure premium (**$204.08**) due to a combination of high frequency (**0.1224**) and moderate severity (**$1,667.83**).
* **Lowest overall cost:** **Area A** has the lowest claim frequency (**0.0817**) and lowest pure premium (**$124.92**).

### B. Outlier Check: Top 10 Largest Claims ('Largest claim amount - Largest_claim_amt .csv')
* **Extreme severity skew:** The single largest claim is **Policy '1120377' (Age '18-24', Area 'B')** at **$4,075,400.56**—nearly 3x higher than the second-largest claim (**Policy '110846'**, Age '18-24', Area 'C' at **$1,404,185.52**).
* **Young driver concentration:** **4 of the top 10 largest claims** (including all top 3: '1120377', '110846', and '2141337') come from the **'18-24' age group**, showing that severe catastrophic losses among young drivers heavily distort regional severity averages (especially in Area B).

---

## 5. Act (Recommendations)
1. **Separate catastrophic outliers from standard pricing:** Exclude or cap extreme million-dollar outlier claims (like Policy '1120377' in Area B) when modelling baseline regional rates so single rare events do not over-penalize standard drivers.
2. **Targeted underwriting for young drivers ('18-24'):** Introduce stricter underwriting rules, higher deductibles, or safe-driving incentives for the '18-24' age bracket, which accounts for the top three largest losses in the portfolio.
3. **Tailor loss-prevention by region:** Focus high-frequency regions like **Area E** and **Area F** on minor-accident prevention and claims-handling efficiency, while focusing **Area B** on high-severity risk mitigation.
