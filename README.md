# Global Payment Rails Empirical Evaluation & Interactive Dashboard (2016–2026)

Interactive 5-page business analytics dashboard and reproducible dataset for **MBAN 700 Capstone**: comparative financial, risk-return, FX-attributed, and portfolio/DCA evaluation of **Visa (V)**, **Mastercard (MA)**, and **American Express (AXP)** versus the **S&P 500 (^GSPC)** over **October 3, 2016 – September 30, 2026** (`2,512` aligned NYSE sessions; `40` calendar quarters `Q4 2016–Q3 2026`).

## Live Dashboard (GitHub Pages)
Once GitHub Pages is enabled in repository **Settings → Pages → Source: GitHub Actions** (or **Deploy from a branch: `main` / `/ (root)`**):

- **Live URL:** `https://anjmapuaschool.github.io/MBAN700-Empirical-evaluation/`

## Key Analytical Components
1. **Executive Synthesis (Fig. 5):** 10-year USD/PHP KPIs, Risk-Return Scatter & Capital Allocation Line, and live Hypothesis Summary (`H01`, `H02a`, `H02b`, `H03`).
2. **Objective 1 — Fundamental Resilience (Fig. 1, H01):** 40-quarter revenue, GAAP net income, margin/EPS trajectories, and YoY/QoQ growth parity tests (standardized AmEx net-of-interest SEC XBRL series).
3. **Objective 2 — USD Risk-Return & Regime Diagnostics (Fig. 2, H02a/H02b):** Distributional diagnostics (skewness, excess kurtosis, Jarque–Bera), paired *t* / Wilcoxon / moving-block bootstrap (`L = 20`, `seed = 42`), Pitman–Morgan correlated variance tests, Jobson–Korkie Sharpe comparison, and Pre-2020 vs. 2020–2026 structural regime split.
4. **Objective 3 — PHP Currency Attribution (Fig. 3):** USD vs. cross-checked USD/PHP compounding (`₱48.27 → ₱62.52`), rolling FX volatility, and Philippine investor return decomposition (`BSP 91-Day T-Bill mean = 3.89%`).
5. **Objective 4 — Portfolio Backtester, Sub-Period Check & DCA (Fig. 4, H03):** Interactive `V / MA / AXP` weighting and rebalancing backtester with daily time-varying **FRED DTB3** risk-free rates for `2016–2020` (`28.25%` vs. `13.91%`; Sharpe `0.99` vs. `0.69`) and `2021–2026` (`10.33%` vs. `13.18%`; Sharpe `0.41` vs. `0.64`), H03 quarterly active spread test, and PHP/USD DCA simulator.

## Running Locally
- **Standalone HTML:** Open `Payment_Rails_Dashboard.html` (or `index.html`) directly in any modern browser.
- **Python CLI / Local HTTP Server:**
  ```bash
  python3 Payment_Rails_Dashboard.py --serve
  ```
- **Streamlit App:**
  ```bash
  pip install -r requirements.txt
  streamlit run Payment_Rails_Dashboard.py
  ```

## Repository Contents
- `index.html` / `Payment_Rails_Dashboard.html` — Standalone interactive dashboard build
- `Payment_Rails_Dashboard.py` — Self-contained Python builder, CLI server, and Streamlit runner
- `dashboard_src/` — Source templates, JS analytics engine, reconciled JSON data, and build/verification scripts
- `Visa_Mastercard_Amex_40Q_Financials_v2.xlsx` — Reconciled 40-quarter SEC financial panel
- `YahooFinance_Daily_FX_and_Stocks_Oct2016_Sep2026_v2.xlsx` — Aligned `2,512`-session equity, S&P 500, and USD/PHP series
- `V_MA_AXP_40Q_Revenue_NetIncome_BasicEPS_QoQ_Oct2016_Sep2026.xlsx` & `sp500_40q_benchmark.xls` — Supporting raw extracts & benchmark
