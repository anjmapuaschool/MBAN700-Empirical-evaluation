require "json"

data_json = File.read(File.join(__dir__, "dashboard_data.json"))
analytics_js = File.read(File.join(__dir__, "analytics.js"))

html = <<~HTML
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Global Payment Rails Analytics Dashboard (2016–2026) | V • MA • AXP • S&P 500</title>
<style>
  :root {
    --bg: #f3f6fa;
    --surface: #ffffff;
    --surface-alt: #f8fafc;
    --border: #e2e8f0;
    --border-strong: #cbd5e1;
    --text: #0f172a;
    --text-muted: #475569;
    --text-subtle: #64748b;
    --navy: #0f172a;
    --navy-light: #1e293b;
    --v-color: #1a56db;
    --ma-color: #ea580c;
    --axp-color: #0d9488;
    --port-color: #7c3aed;
    --sp-color: #475569;
    --fx-color: #059669;
    --pos: #059669;
    --neg: #dc2626;
    --warn: #d97706;
    --radius: 10px;
    --shadow: 0 1px 3px rgba(15, 23, 42, 0.06), 0 1px 2px rgba(15, 23, 42, 0.04);
  }

  * { box-sizing: border-box; margin: 0; padding: 0; }
  body {
    font-family: -apple-system, BlinkMacSystemFont, "Inter", "Segoe UI", Roboto, sans-serif;
    background: var(--bg);
    color: var(--text);
    line-height: 1.5;
    font-size: 14px;
    -webkit-font-smoothing: antialiased;
  }
  .num { font-variant-numeric: tabular-nums; }
  a { color: var(--v-color); text-decoration: none; }
  a:hover { text-decoration: underline; }

  /* Header */
  .topbar {
    background: var(--navy);
    color: #fff;
    position: sticky;
    top: 0;
    z-index: 100;
    box-shadow: 0 2px 10px rgba(15, 23, 42, 0.18);
  }
  .topbar-inner {
    max-width: 1440px;
    margin: 0 auto;
    padding: 14px 24px 0 24px;
  }
  .topbar-row {
    display: flex;
    flex-wrap: wrap;
    align-items: center;
    justify-content: space-between;
    gap: 12px;
    padding-bottom: 12px;
  }
  .brand h1 {
    font-size: 18px;
    font-weight: 700;
    letter-spacing: -0.01em;
    color: #fff;
  }
  .brand p {
    font-size: 12px;
    color: #94a3b8;
    margin-top: 2px;
  }
  .global-controls {
    display: flex;
    flex-wrap: wrap;
    align-items: center;
    gap: 8px;
  }
  .ctrl-pill {
    display: inline-flex;
    align-items: center;
    gap: 6px;
    background: var(--navy-light);
    border: 1px solid #334155;
    border-radius: 8px;
    padding: 4px 9px;
    font-size: 11.5px;
    color: #e2e8f0;
  }
  .seg-btn {
    border: none;
    background: transparent;
    color: #94a3b8;
    font-size: 11.5px;
    font-weight: 600;
    padding: 4px 9px;
    border-radius: 6px;
    cursor: pointer;
    transition: all 0.15s;
  }
  .seg-btn.active { background: #3b82f6; color: #fff; }
  .ctrl-pill input[type="number"] {
    width: 62px;
    background: #0f172a;
    color: #fff;
    border: 1px solid #475569;
    border-radius: 5px;
    padding: 2px 5px;
    font-size: 11.5px;
    text-align: right;
  }
  .btn-print {
    background: #1e293b;
    color: #e2e8f0;
    border: 1px solid #475569;
    border-radius: 8px;
    padding: 6px 11px;
    font-size: 11.5px;
    font-weight: 600;
    cursor: pointer;
  }
  .btn-print:hover { background: #334155; }

  /* Tabs */
  .nav-tabs {
    display: flex;
    flex-wrap: wrap;
    gap: 4px;
    border-top: 1px solid rgba(255,255,255,0.08);
    padding-top: 6px;
  }
  .nav-tab {
    background: transparent;
    border: none;
    color: #94a3b8;
    font-size: 12.3px;
    font-weight: 600;
    padding: 8px 11px;
    border-bottom: 3px solid transparent;
    cursor: pointer;
    white-space: nowrap;
    transition: color 0.15s, border-color 0.15s;
  }
  .nav-tab:hover { color: #f8fafc; }
  .nav-tab.active { color: #ffffff; border-bottom-color: #3b82f6; }

  /* Main Layout */
  .container {
    max-width: 1440px;
    margin: 0 auto;
    padding: 20px 24px 42px 24px;
  }
  .page { display: none; }
  .page.active { display: block; }

  .section-header {
    display: flex;
    flex-wrap: wrap;
    justify-content: space-between;
    align-items: flex-end;
    gap: 12px;
    margin-bottom: 16px;
  }
  .section-header h2 { font-size: 20px; font-weight: 700; color: var(--navy); }
  .section-header p { font-size: 13px; color: var(--text-muted); margin-top: 2px; }

  /* Badges */
  .badge-strip { display: flex; flex-wrap: wrap; gap: 8px; margin-bottom: 16px; }
  .badge {
    display: inline-flex;
    align-items: center;
    gap: 6px;
    padding: 5px 10px;
    border-radius: 6px;
    font-size: 11.8px;
    font-weight: 600;
    border: 1px solid;
  }
  .badge-audited { background: #ecfdf5; color: #065f46; border-color: #a7f3d0; }
  .badge-ttm { background: #fffbeb; color: #92400e; border-color: #fde68a; }
  .badge-info { background: #eff6ff; color: #1e40af; border-color: #bfdbfe; }
  .badge-retain { background: #f1f5f9; color: #334155; border-color: #cbd5e1; }
  .badge-reject { background: #fef2f2; color: #991b1b; border-color: #fecaca; }

  /* Grids */
  .grid-5 { display: grid; grid-template-columns: repeat(5, 1fr); gap: 14px; margin-bottom: 18px; }
  .grid-4 { display: grid; grid-template-columns: repeat(4, 1fr); gap: 14px; margin-bottom: 18px; }
  .grid-3 { display: grid; grid-template-columns: repeat(3, 1fr); gap: 14px; margin-bottom: 18px; }
  .grid-2 { display: grid; grid-template-columns: repeat(2, 1fr); gap: 16px; margin-bottom: 18px; }
  .grid-2-1 { display: grid; grid-template-columns: 1.42fr 1fr; gap: 16px; margin-bottom: 18px; }
  .grid-2-1 > * { min-width: 0; }
  @media (max-width: 1180px) {
    .grid-5 { grid-template-columns: repeat(3, 1fr); }
    .grid-4 { grid-template-columns: repeat(2, 1fr); }
    .grid-2, .grid-2-1, .grid-3 { grid-template-columns: 1fr; }
  }
  @media (max-width: 720px) {
    .grid-5, .grid-4 { grid-template-columns: 1fr; }
  }

  .card {
    background: var(--surface);
    border: 1px solid var(--border);
    border-radius: var(--radius);
    padding: 16px 18px;
    box-shadow: var(--shadow);
  }
  .card-title {
    font-size: 14px;
    font-weight: 700;
    color: var(--navy);
    margin-bottom: 4px;
    display: flex;
    flex-wrap: wrap;
    align-items: center;
    justify-content: space-between;
    gap: 8px;
    overflow: visible;
  }
  .card-sub { font-size: 12px; color: var(--text-subtle); margin-bottom: 12px; }

  /* KPI Cards */
  .kpi-card {
    background: var(--surface);
    border: 1px solid var(--border);
    border-top: 4px solid var(--navy);
    border-radius: var(--radius);
    padding: 14px 16px;
    box-shadow: var(--shadow);
  }
  .kpi-label {
    font-size: 12px;
    font-weight: 700;
    color: var(--text-muted);
    display: flex;
    justify-content: space-between;
    align-items: center;
    gap: 6px;
  }
  .kpi-value {
    font-size: 23px;
    font-weight: 800;
    margin: 6px 0 4px 0;
    color: var(--navy);
    letter-spacing: -0.02em;
  }
  .kpi-meta {
    display: grid;
    grid-template-columns: 1fr 1fr;
    gap: 4px 10px;
    font-size: 11.5px;
    color: var(--text-muted);
    border-top: 1px solid var(--border);
    padding-top: 8px;
    margin-top: 6px;
  }
  .kpi-meta span b { color: var(--text); }

  /* Toolbar */
  .toolbar {
    display: flex;
    flex-wrap: wrap;
    align-items: center;
    gap: 10px;
    margin-bottom: 14px;
    background: var(--surface);
    border: 1px solid var(--border);
    padding: 10px 14px;
    border-radius: var(--radius);
  }
  .toolbar label { font-size: 12px; font-weight: 600; color: var(--text-muted); margin-right: 4px; }
  .btn-group {
    display: inline-flex;
    background: var(--surface-alt);
    border: 1px solid var(--border);
    border-radius: 7px;
    padding: 2px;
  }
  .btn-opt {
    border: none;
    background: transparent;
    padding: 5px 10px;
    font-size: 12px;
    font-weight: 600;
    color: var(--text-muted);
    border-radius: 5px;
    cursor: pointer;
  }
  .btn-opt.active { background: var(--navy); color: #fff; }
  .btn-action {
    border: 1px solid var(--border-strong);
    background: var(--surface);
    color: var(--navy);
    padding: 5px 11px;
    font-size: 12px;
    font-weight: 600;
    border-radius: 6px;
    cursor: pointer;
  }
  .btn-action:hover { background: var(--surface-alt); }
  select, input[type="text"], input[type="number"] {
    border: 1px solid var(--border-strong);
    border-radius: 6px;
    padding: 5px 8px;
    font-size: 12.5px;
    color: var(--text);
    background: #fff;
  }

  /* Charts */
  .chart-wrap { position: relative; width: 100%; height: 295px; }
  .chart-wrap.tall { height: 335px; }
  .chart-wrap.short { height: 245px; }
  .chart-wrap canvas { width: 100%; height: 100%; display: block; }
  .chart-legend { display: flex; flex-wrap: wrap; gap: 10px; margin-bottom: 8px; }
  .legend-item {
    display: inline-flex;
    align-items: center;
    gap: 6px;
    font-size: 11.5px;
    font-weight: 600;
    color: var(--text-muted);
    cursor: pointer;
    padding: 2px 7px;
    border-radius: 5px;
    border: 1px solid transparent;
    user-select: none;
  }
  .legend-item:hover { background: var(--surface-alt); border-color: var(--border); }
  .legend-item.muted { opacity: 0.38; text-decoration: line-through; }
  .legend-dot { width: 10px; height: 10px; border-radius: 2px; display: inline-block; }

  .chart-tooltip {
    position: fixed;
    pointer-events: none;
    background: rgba(15, 23, 42, 0.95);
    color: #f8fafc;
    padding: 8px 11px;
    border-radius: 7px;
    font-size: 11.5px;
    box-shadow: 0 8px 20px rgba(0,0,0,0.22);
    z-index: 999;
    display: none;
    min-width: 175px;
  }
  .chart-tooltip .tt-date { font-weight: 700; color: #93c5fd; margin-bottom: 4px; border-bottom: 1px solid rgba(255,255,255,0.14); padding-bottom: 3px; }
  .chart-tooltip .tt-row { display: flex; justify-content: space-between; gap: 14px; margin: 2px 0; }

  /* Tables — Fit to Screen Width (No Horizontal Scroll on Desktop) */
  .table-scroll {
    overflow-x: hidden;
    max-height: 430px;
    overflow-y: auto;
    border: 1px solid var(--border);
    border-radius: 8px;
  }
  @media (max-width: 820px) {
    .table-scroll { overflow-x: auto; }
  }
  table {
    width: 100%;
    border-collapse: collapse;
    font-size: 11.8px;
    table-layout: auto;
  }
  th, td {
    padding: 7px 8px;
    text-align: left;
    border-bottom: 1px solid var(--border);
    white-space: normal;
    word-break: break-word;
    vertical-align: middle;
  }
  th {
    background: var(--surface-alt);
    font-weight: 700;
    font-size: 11.2px;
    line-height: 1.25;
    color: var(--navy);
    position: sticky;
    top: 0;
    z-index: 2;
  }
  td.r, th.r { text-align: right; }
  td.r { white-space: nowrap; }
  table .badge { white-space: normal; line-height: 1.25; display: inline-block; }
  .table-compact th, .table-compact td { padding: 6px 5px; font-size: 11.2px; }
  .table-compact th { font-size: 10.6px; }
  .table-mini th, .table-mini td { padding: 4px 4px; font-size: 10.1px; line-height: 1.22; }
  .table-mini th { font-size: 9.6px; }
  #tblRegimeCheck th, #tblRegimeCheck td { padding: 3px 3px; font-size: 9.6px; line-height: 1.2; }
  #tblRegimeCheck th { font-size: 9.2px; }
  #tblRegimeCheck th:first-child, #tblRegimeCheck td:first-child { min-width: 118px; white-space: nowrap; padding-right: 6px; }
  tr:hover td { background: #f8fafc; }
  .pos { color: var(--pos); font-weight: 600; }
  .neg { color: var(--neg); font-weight: 600; }

  /* Heatmap */
  .heatmap-table td, .heatmap-table th {
    text-align: center;
    padding: 9px 6px;
    font-weight: 600;
    border: 1px solid #fff;
  }

  /* Sliders */
  .slider-group { margin-bottom: 12px; }
  .slider-head { display: flex; justify-content: space-between; font-size: 12.5px; font-weight: 600; margin-bottom: 4px; }
  input[type="range"] { width: 100%; accent-color: var(--navy); cursor: pointer; }

  /* Callouts, Impact Boxes, Footer & Disclaimer */
  .callout {
    background: #f8fafc;
    border-left: 4px solid var(--v-color);
    border-radius: 0 8px 8px 0;
    padding: 11px 14px;
    font-size: 12.5px;
    color: var(--text-muted);
    margin-top: 12px;
  }
  .impact-box {
    background: linear-gradient(135deg, #f8fafc 0%, #eff6ff 100%);
    border: 1px solid #cbd5e1;
    border-left: 5px solid var(--navy);
    border-radius: 10px;
    padding: 16px 20px;
    margin-top: 18px;
    box-shadow: var(--shadow);
  }
  .impact-box .impact-tag {
    display: inline-block;
    font-size: 10.5px;
    font-weight: 800;
    letter-spacing: 0.06em;
    text-transform: uppercase;
    color: #1e40af;
    background: #dbeafe;
    padding: 3px 8px;
    border-radius: 4px;
    margin-bottom: 6px;
  }
  .impact-box h3 { font-size: 15.5px; font-weight: 700; color: var(--navy); margin-bottom: 8px; }
  .impact-box p { font-size: 13px; color: var(--text); margin-bottom: 8px; line-height: 1.55; }
  .impact-box ul { padding-left: 18px; margin: 0; }
  .impact-box li { font-size: 12.8px; color: var(--text-muted); margin-bottom: 4px; line-height: 1.5; }
  .impact-box li strong { color: var(--navy); }
  .disclaimer {
    background: #fffbeb;
    border: 1px solid #fde68a;
    border-left: 4px solid #d97706;
    border-radius: 8px;
    padding: 12px 16px;
    font-size: 12px;
    color: #78350f;
    margin-top: 16px;
  }
  .repro-footer {
    max-width: 1440px;
    margin: 0 auto 28px auto;
    padding: 14px 24px;
    font-size: 12px;
    color: var(--text-subtle);
    border-top: 1px solid var(--border);
    display: flex;
    flex-wrap: wrap;
    justify-content: space-between;
    gap: 10px;
  }

  @media print {
    .topbar { position: static; }
    .nav-tabs, .btn-print, .toolbar { display: none !important; }
    .page { display: block !important; page-break-after: always; }
  }
</style>
</head>
<body>

<header class="topbar">
  <div class="topbar-inner">
    <div class="topbar-row">
      <div class="brand">
        <h1>Global Payment Rails Analytics Dashboard (2016–2026)</h1>
        <p>Empirical Evaluation of Visa (V), Mastercard (MA), American Express (AXP) &amp; S&amp;P 500 (^GSPC) | Mapúa University MBAN Capstone</p>
      </div>
      <div class="global-controls">
        <div class="ctrl-pill">
          <span>Valuation:</span>
          <button class="seg-btn active" id="btnUsd" onclick="setCurrency('USD')">USD ($)</button>
          <button class="seg-btn" id="btnPhp" onclick="setCurrency('PHP')">PHP (₱)</button>
        </div>
        <div class="ctrl-pill" title="FRED Daily U.S. 3-Month Treasury Bill series (DTB3, 2016–2026 period mean = 2.43%) used for USD Sharpe & Sortino">
          <label for="rfUsdInput">USD Rf (FRED DTB3 %):</label>
          <input type="number" id="rfUsdInput" value="2.43" step="0.05" min="0" max="15" onchange="setRfUsd(this.value)">
        </div>
        <div class="ctrl-pill" title="Bangko Sentral ng Pilipinas 91-Day Treasury Bill rate (2016–2026 period mean = 3.89%) used for PHP Sharpe & Sortino">
          <label for="rfPhpInput">PHP Rf (BSP 91D %):</label>
          <input type="number" id="rfPhpInput" value="3.89" step="0.05" min="0" max="15" onchange="setRfPhp(this.value)">
        </div>
        <button class="btn-print" onclick="window.print()">Print / PDF</button>
      </div>
    </div>
    <nav class="nav-tabs" id="navTabs">
      <button class="nav-tab active" data-page="1" onclick="showPage(1)">1. Executive Synthesis (Fig. 5)</button>
      <button class="nav-tab" data-page="2" onclick="showPage(2)">2. Obj. 1: Fundamentals (Fig. 1)</button>
      <button class="nav-tab" data-page="3" onclick="showPage(3)">3. Obj. 2: USD Risk-Return (Fig. 2)</button>
      <button class="nav-tab" data-page="4" onclick="showPage(4)">4. Obj. 3: PHP Attribution (Fig. 3)</button>
      <button class="nav-tab" data-page="5" onclick="showPage(5)">5. Obj. 4: Portfolio &amp; DCA (Fig. 4)</button>
    </nav>
  </div>
</header>

<div id="tooltip" class="chart-tooltip"></div>

<main class="container">

  <!-- ==================== PAGE 1: EXECUTIVE SYNTHESIS ==================== -->
  <section id="page1" class="page active">
    <div class="section-header">
      <div>
        <h2>Executive Synthesis &amp; Hypothesis Overview</h2>
        <p>Integrated 10-year longitudinal view across 40 SEC quarters (Q4 2016–Q3 2026) and 2,512 aligned NYSE trading sessions (Oct 3, 2016–Sep 30, 2026).</p>
      </div>
      <div class="badge-strip" style="margin-bottom:0;">
        <span class="badge badge-info">SDG Target 8.10 Aligned</span>
      </div>
    </div>

    <div class="badge-strip">
      <span class="badge badge-audited">✓ Visa (V) FY2026: Audited Form 10-K (Filed Nov 5, 2026) — $45,903M Rev | $23,504M NI</span>
      <span class="badge badge-ttm">◔ Mastercard (MA) &amp; Amex (AXP): Audited FY2017–FY2025 (10-K) | 2026 Unaudited TTM (10-Q through Q3 2026)</span>
      <span class="badge badge-info">Standard Arithmetic Sharpe/Sortino (MAR=Rf): USD FRED DTB3 = <span id="p1RfUsdBadge">2.43%</span> | PHP BSP 91D = <span id="p1RfPhpBadge">3.89%</span></span>
    </div>

    <div class="grid-5" id="p1KpiGrid"></div>

    <div class="grid-2-1">
      <div class="card">
        <div class="card-title">
          <span>Base-100 Wealth Indexation (<span class="curLabel">USD</span>, Oct 3, 2016 = 100)</span>
          <span class="badge badge-info" id="p1CurBadge">USD Denominated</span>
        </div>
        <div class="card-sub">Daily split-adjusted closing price compounding (including daily ^GSPC; T = 9.9904 calendar years); illustrative 45/40/15 portfolio rebalanced daily.</div>
        <div class="chart-legend" id="legP1Wealth"></div>
        <div class="chart-wrap tall"><canvas id="chartP1Wealth"></canvas></div>
      </div>

      <div class="card">
        <div class="card-title"><span>Figure 5: Risk vs. Return Frontier (<span class="curLabel">USD</span>)</span></div>
        <div class="card-sub">Annualized Volatility (%) vs. Arithmetic Mean Return (%) &amp; Capital Allocation Line (Rf = <span class="activeRfLabel">2.43%</span>, <span id="fig5CalLabel">Sharpe = 0.68</span>).</div>
        <div class="chart-wrap tall"><canvas id="chartP1Scatter"></canvas></div>
      </div>
    </div>

    <div class="card" style="margin-bottom:18px;">
      <div class="card-title">Formal Hypothesis Decision Summary (α = 0.05)</div>
      <div class="card-sub">Live statistical inference: H01 (ANOVA/KW), H02a (Paired t/Wilcoxon/Block-Bootstrap L=20), H02b (Pitman–Morgan &amp; Block-Bootstrap Δσ), and H03 (Paired t/Wilcoxon).</div>
      <div class="table-scroll" style="max-height:none;">
        <table id="tblHypothesisSummary"></table>
      </div>
    </div>

    <div class="card">
      <div class="card-title">Methodological Limitations (§3.9), Hindsight-Bias Safeguards &amp; Reproducibility Links</div>
      <div class="card-sub">Aligned with Manuscript_Final_V4_8 across all seven methodological boundaries, currency-specific benchmarks, and correlated return tests.</div>
      <div class="grid-2" style="margin-bottom:0;">
        <ul style="padding-left:18px;font-size:12.2px;color:var(--text-muted);line-height:1.55;">
          <li><strong>1. Price-Return Scope:</strong> Split-adjusted closing prices exclude cash dividends, withholding taxes, brokerage fees, and bid-ask slippage (slightly understating higher-yielding AXP and S&amp;P 500 total return vs. V/MA).</li>
          <li><strong>2. Currency-Specific Rf Benchmarks:</strong> USD uses daily FRED 3-Month T-Bill yields (<strong>DTB3</strong>, mean <strong>2.43%</strong>); PHP uses period-mean BSP 91-Day T-Bill rate (<strong>3.89%</strong>, omitting intraday funding spreads).</li>
          <li><strong>3. Idealized Daily Rebalancing:</strong> Constant-weight daily rebalancing provides an analytical baseline and incurs higher turnover than monthly/quarterly rebalancing.</li>
          <li><strong>4. Secondary Aggregator Feeds:</strong> Yahoo Finance daily feeds required cross-validation against SEC 10-K/Q and BSP records (Nov 17, 2016 ₱43.70 glitch replaced with ₱49.04).</li>
        </ul>
        <ul style="padding-left:18px;font-size:12.2px;color:var(--text-muted);line-height:1.55;">
          <li><strong>5. H03 Statistical Power (N=39):</strong> 39 paired quarters yield limited power to detect small quarterly alpha amid 5.73% tracking volatility.</li>
          <li><strong>6. No Causal Fintech Variable:</strong> Absence of a longitudinal wallet-volume series restricts conclusions to comparative resilience and coexistence.</li>
          <li><strong>7. Illustrative Weights &amp; Sub-Period Check:</strong> 45/40/15 weights are illustrative (not fitted ex-post); 2016–2020 vs. 2021–2026 serves as a sub-period robustness check.</li>
          <li><strong>Source Package (Shared Google Drive, Anyone with Link):</strong> <a href="https://drive.google.com/drive/folders/1he5yb5ejtfxl0j3dO9DKWwMzhAW2DJ5w" target="_blank" rel="noopener">Shared Google Drive Repository</a> · <a href="Manuscript_Final_V4_8.docx">Manuscript V4_8.docx</a> · <a href="YahooFinance_Daily_FX_and_Stocks_Oct2016_Sep2026_v2.xlsx">YahooFinance v2.xlsx</a> · <a href="Visa_Mastercard_Amex_40Q_Financials_v2.xlsx">40Q Financials v2.xlsx</a></li>
        </ul>
      </div>
    </div>

    <div class="impact-box" style="border-left-color:var(--port-color);">
      <span class="impact-tag">Executive Takeaway — Cross-Objective Synthesis (V4_8)</span>
      <h3>Incumbent Payment Rails Sustained Accounting Resilience—Though Post-2020 Equity Performance Lagged the S&amp;P 500</h3>
      <p>Across 2016–2026, Visa, Mastercard, and American Express compounded USD wealth by <strong>4.34x–5.41x</strong> (and <strong>5.62x–7.01x</strong> in PHP) alongside resilient revenue and margin durability. However, sub-period decomposition shows that 45/40/15 outperformance occurred during <strong>2016–2020</strong> (<strong>28.25%</strong> vs. <strong>13.91%</strong> CAGR), whereas <strong>2021–2026</strong> trailed the S&amp;P 500 (<strong>10.33%</strong> vs. <strong>13.18%</strong> CAGR).</p>
      <ul>
        <li><strong>Coexistence Over Displacement:</strong> Without an explicit fintech transaction-share variable, the evidence supports incumbent coexistence and accounting durability rather than proving causal fintech displacement.</li>
        <li><strong>Correlated Variance &amp; Non-Significant Alpha:</strong> High equity coupling (<strong>r = 0.65–0.90</strong>) leaves the 45/40/15 portfolio exposed to systemic drawdowns (<strong>-40.25%</strong>) with no statistically significant Sharpe spread over Mastercard (<strong>0.68 vs. 0.67, p = 0.9028</strong>) or quarterly alpha over the S&amp;P 500 (<strong>p = 0.2295</strong>).</li>
      </ul>
    </div>

    <div class="disclaimer">
      <strong>Conditional Decision-Support &amp; Investment Disclaimer (Section 5.4):</strong> This dashboard is developed strictly for academic research and conditional educational decision support. Outputs do not constitute personalized investment, financial, legal, or tax advice, nor a solicitation to buy or sell securities. Historical financial and market performance is not indicative of future results.
    </div>
  </section>

  <!-- ==================== PAGE 2: OBJECTIVE 1 - FUNDAMENTAL RESILIENCE ==================== -->
  <section id="page2" class="page">
    <div class="section-header">
      <div>
        <h2>Objective 1: Fundamental Financial Resilience — Figure 1 (RQ1 &amp; H01)</h2>
        <p>40 calendar-aligned quarters (Q4 2016–Q3 2026) from SEC Form 10-K / 10-Q filings; AmEx standardized to <em>Total revenues net of interest expense</em>.</p>
      </div>
      <div class="badge-strip" style="margin-bottom:0;">
        <span class="badge badge-audited">V FY2026 Audited 10-K</span>
        <span class="badge badge-ttm">MA / AXP 2026 Unaudited TTM (10-Q)</span>
      </div>
    </div>

    <div class="grid-3" id="p2KpiGrid"></div>

    <div class="toolbar">
      <label>Aggregation:</label>
      <div class="btn-group">
        <button class="btn-opt active" id="btnQView" onclick="setFinMode('quarterly')">40 Quarters (Q4 2016–Q3 2026)</button>
        <button class="btn-opt" id="btnAView" onclick="setFinMode('annual')">Annualized / Calendar Years (2017–2026)</button>
      </div>
      <label style="margin-left:10px;">Growth View:</label>
      <div class="btn-group">
        <button class="btn-opt active" id="btnQoq" onclick="setGrowthMode('qoq')">QoQ Revenue Growth (%)</button>
        <button class="btn-opt" id="btnYoy" onclick="setGrowthMode('yoy')">YoY Revenue Growth (%)</button>
      </div>
    </div>

    <div class="grid-2">
      <div class="card">
        <div class="card-title">Figure 1A: Revenue Trajectory ($ Billions)</div>
        <div class="card-sub">Single standardized SEC XBRL series: AmEx Total Revenues Net of Interest Expense (Q4 2016 = $8.022B to Q3 2026 = $20.062B).</div>
        <div class="chart-legend" id="legP2Rev"></div>
        <div class="chart-wrap"><canvas id="chartP2Rev"></canvas></div>
      </div>

      <div class="card">
        <div class="card-title">Figure 1B: GAAP Net Income ($ Billions)</div>
        <div class="card-sub">Open-loop rails vs. closed-loop credit across all 40 quarters (AXP NetIncomeLoss populated Q4 2016–Q3 2026 via SEC EDGAR XBRL).</div>
        <div class="chart-legend" id="legP2Ni"></div>
        <div class="chart-wrap"><canvas id="chartP2Ni"></canvas></div>
      </div>

      <div class="card">
        <div class="card-title">Figure 1C: Net Profit Margin (%) &amp; GAAP Basic EPS ($)</div>
        <div class="card-sub">Net Margin (%) shown by default to match open-loop vs. closed-loop margin analysis; toggle to Basic EPS ($) anytime.</div>
        <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:6px; flex-wrap:wrap; gap:6px;">
          <div class="chart-legend" id="legP2Eps" style="margin-bottom:0;"></div>
          <div class="btn-group">
            <button class="btn-opt active" id="btnMarginMetric" onclick="setSubMetric('margin')">Net Margin (%)</button>
            <button class="btn-opt" id="btnEpsMetric" onclick="setSubMetric('eps')">Basic EPS ($)</button>
          </div>
        </div>
        <div class="chart-wrap"><canvas id="chartP2Eps"></canvas></div>
      </div>

      <div class="card">
        <div class="card-title" id="p2GrowthTitle">Figure 1D: Quarterly QoQ Revenue Growth (%)</div>
        <div class="card-sub" id="p2GrowthSub">Re-run H01 test on standardized revenue series across V, MA, and AXP.</div>
        <div class="chart-legend" id="legP2Growth"></div>
        <div class="chart-wrap"><canvas id="chartP2Growth"></canvas></div>
      </div>
    </div>

    <div class="card" style="margin-bottom:18px;">
      <div class="card-title">Table 1: Re-Run H01 Hypothesis Tests &amp; 10-Year Financial Summary (Standardized AmEx Definition)</div>
      <div class="card-sub">Live parametric (One-Way ANOVA), Kruskal-Wallis, and Pre-2020 vs. 2020–2026 Welch regime tests computed directly from the 40Q SEC XBRL-standardized <code>Visa_Mastercard_Amex_40Q_Financials_v2.xlsx</code>.</div>
      <div class="table-scroll" style="max-height:none;">
        <table id="tblObj1Summary"></table>
      </div>
    </div>

    <div class="card">
      <div class="card-title">
        <span>40-Quarter SEC Financial Dataset (Q4 2016 – Q3 2026)</span>
        <input type="text" id="finSearch" placeholder="Filter by year (e.g. 2020 or 2026)..." oninput="renderFinTable()" style="width:230px;">
      </div>
      <div class="card-sub">All 40 quarters from <code>Visa_Mastercard_Amex_40Q_Financials_v2.xlsx</code> (*AmEx rebuilt from SEC EDGAR XBRL <code>RevenuesNetOfInterestExpense</code> &amp; <code>NetIncomeLoss</code>).</div>
      <div class="table-scroll">
        <table id="tbl40Q" class="table-compact"></table>
      </div>
    </div>

    <div class="impact-box" style="border-left-color:var(--v-color);">
      <span class="impact-tag">Key Analytical Insight — Objective 1 (RQ1 &amp; H01)</span>
      <h3>Statistically Indistinguishable Top-Line Growth (H01 Retained), Powered by Two Distinct Operating Models</h3>
      <p>On the clean 40-quarter SEC XBRL net-of-interest series for American Express (<strong>$8.022B</strong> in Q4 2016 to <strong>$20.062B</strong> in Q3 2026; TTM = <strong>$77.586B</strong>), H01 confirms no statistically significant difference in quarterly QoQ revenue growth across V, MA, and AXP (QoQ ANOVA <strong>F = 0.2775, p = 0.7582</strong>; Kruskal-Wallis <strong>H = 0.8045, p = 0.6688</strong>; YoY ANOVA <strong>F = 0.9584, p = 0.3868</strong>).</p>
      <ul>
        <li><strong>Open-Loop Margin Advantage (~3×):</strong> Asset-light four-party networks Visa (<strong>49.99%</strong> mean quarterly net margin; FY2026 audited 10-K revenue <strong>$45.903B</strong>, NI <strong>$23.504B</strong>) and Mastercard (<strong>43.12%</strong>) convert processing fees into more than triple the net margin of American Express (<strong>14.23%</strong> quarterly mean; <strong>14.51%</strong> 40Q aggregate margin on <strong>$75.09B</strong> total NI).</li>
        <li><strong>Closed-Loop Scale vs. Credit Cycle:</strong> American Express generated the largest cumulative revenue base (<strong>$517.4B</strong> on SEC net-of-interest basis) by integrating card issuance and lending, explaining its higher sensitivity to credit-loss provisions and one-time tax charges (Q4 2017 TCJA NI = <strong>-$1.206B</strong>).</li>
      </ul>
    </div>
  </section>

  <!-- ==================== PAGE 3: OBJECTIVE 2 - USD RISK-RETURN ==================== -->
  <section id="page3" class="page">
    <div class="section-header">
      <div>
        <h2>Objective 2: USD Market Performance &amp; Correlated Return Inference — Figure 2 (RQ2 &amp; H02)</h2>
        <p>2,512 aligned NYSE trading sessions (October 3, 2016 – September 30, 2026); S&amp;P 500 metrics computed from daily <code>^GSPC</code> closes.</p>
      </div>
    </div>

    <div class="toolbar">
      <label>Sample Window:</label>
      <div class="btn-group">
        <button class="btn-opt active" onclick="setRegimeWindow('all', this)">Full 10Y (2016–2026)</button>
        <button class="btn-opt" onclick="setRegimeWindow('pre2020', this)">Pre-COVID (2016–2019)</button>
        <button class="btn-opt" onclick="setRegimeWindow('covid', this)">COVID Shock (2020)</button>
        <button class="btn-opt" onclick="setRegimeWindow('post2020', this)">2020–2026 Regime</button>
        <button class="btn-opt" onclick="setRegimeWindow('holdout', this)">Sub-Period (2021–2026)</button>
      </div>
      <label style="margin-left:10px;">Price Chart Scale:</label>
      <div class="btn-group">
        <button class="btn-opt active" id="btnP3Norm" onclick="setP3Scale('norm')">Base-100 Wealth</button>
        <button class="btn-opt" id="btnP3Raw" onclick="setP3Scale('raw')">Raw USD Close ($)</button>
      </div>
    </div>

    <div class="card" style="margin-bottom:18px;">
      <div class="card-title">Table 2.1: Verified Daily USD Closing Range, Distributional Diagnostics &amp; Standard Risk-Adjusted Performance (FRED DTB3 Rf = <span class="rfUsdLabel">2.43%</span>)</div>
      <div class="card-sub">Standard Sharpe &amp; Sortino = (Annualized Arithmetic Mean Return − USD Rf) ÷ Ann. Volatility / Downside Deviation (MAR = Rf). Skewness, excess kurtosis, and Jarque–Bera confirm leptokurtic tails (p &lt; 0.0001). S&amp;P 500 computed strictly from daily <code>^GSPC</code> closes (N=2,512).</div>
      <div class="table-scroll" style="max-height:none;">
        <table id="tblTable2" class="table-compact"></table>
      </div>
    </div>

    <div class="grid-2">
      <div class="card">
        <div class="card-title" id="p3PriceTitle">Figure 2A: Base-100 USD Wealth Indexation</div>
        <div class="card-sub">Includes Q1 2020 COVID-19 liquidity shock marker and daily ^GSPC benchmark.</div>
        <div class="chart-legend" id="legP3Price"></div>
        <div class="chart-wrap"><canvas id="chartP3Price"></canvas></div>
      </div>

      <div class="card">
        <div class="card-title">Figure 2B: Rolling 90-Day Annualized Volatility (%)</div>
        <div class="card-sub">Highlights the Q1 2020 shock where AXP annualized volatility spiked above 90%.</div>
        <div class="chart-legend" id="legP3Vol"></div>
        <div class="chart-wrap"><canvas id="chartP3Vol"></canvas></div>
      </div>

      <div class="card">
        <div class="card-title">Figure 2C: Underwater Drawdown Curves (%)</div>
        <div class="card-sub">Peak-to-trough declines: Visa (-36.36%) shallowest vs. Amex (-49.64%) deepest.</div>
        <div class="chart-legend" id="legP3DD"></div>
        <div class="chart-wrap"><canvas id="chartP3DD"></canvas></div>
      </div>

      <div class="card">
        <div class="card-title">Figure 2D: Daily USD Return Correlation Matrix (Pearson r, N = 2,511)</div>
        <div class="card-sub">Strong V–MA co-movement (r = 0.90) confirms correlated returns requiring paired &amp; bootstrap tests.</div>
        <div id="heatmapContainer" style="margin-top:8px;"></div>
      </div>
    </div>

    <div class="grid-2" style="align-items:start;">
      <div class="card">
        <div class="card-title">Table 2.2: Split Tests — Mean Returns (H02a), Correlated Variances (H02b) &amp; Sharpe Comparison</div>
        <div class="card-sub">Paired t / Wilcoxon (norm. approx.) + Moving-Block Bootstrap (L=20, seed=42), Pitman–Morgan variance t(2509), and Jobson–Korkie (Memmel) Sharpe test.</div>
        <div class="table-scroll" style="max-height:none; overflow:visible;">
          <table id="tblH02Tests" class="table-mini"></table>
        </div>
      </div>
      <div class="card">
        <div class="card-title">Table 2.3: Structural Regime Comparison (Pre-2020 vs. 2020–2026)</div>
        <div class="card-sub">Tests change over time in mean returns (Welch t-test) and volatility (Levene F-test) pre-2020 (Oct 2016–Dec 2019) vs. 2020–2026 (from Jan 2, 2020).</div>
        <div class="table-scroll" style="max-height:none; overflow:visible;">
          <table id="tblRegimeCheck" class="table-mini"></table>
        </div>
      </div>
    </div>

    <div class="impact-box" style="border-left-color:var(--ma-color);">
      <span class="impact-tag">Key Analytical Insight — Objective 2 (RQ2 &amp; H02, V4_8)</span>
      <h3>Indistinguishable Daily Mean Returns (H02a Retained), Correlated Variance Divergence (H02b Rejected) &amp; 2020 Volatility Step-Up</h3>
      <p>Accounting for contemporaneous return correlation (<strong>r = 0.65–0.90</strong>) and fat-tailed returns (excess kurtosis <strong>9.9–19.8</strong>; Jarque–Bera <strong>p &lt; 0.0001</strong>), paired t-tests, Wilcoxon tests, and moving-block bootstrap CIs (L=20) confirm no mean-return difference (<strong>H02a retained</strong>), whereas Pitman–Morgan tests confirm significant variance differences across every pair (<strong>p &lt; 0.0001 → H02b rejected</strong>).</p>
      <ul>
        <li><strong>Standard Risk-Adjusted Profile (FRED DTB3 Rf = 2.43%):</strong> The 45/40/15 portfolio recorded a <strong>0.68</strong> Sharpe ratio (<strong>0.99</strong> Sortino at constant 2.43% Rf; <strong>0.98</strong> under daily <code>DTB3_t</code>) vs. Mastercard (<strong>0.67 / 0.97</strong>) and S&amp;P 500 (<strong>0.66 / 0.92</strong>); Jobson–Korkie tests confirm the small full-sample Sharpe spread over S&amp;P 500 (<strong>+0.02, p = 0.9052</strong>) or MA (<strong>+0.01, p = 0.9028</strong>) is not significant.</li>
        <li><strong>Structural Regime Split:</strong> Welch t-tests show no statistically significant shift in daily mean returns post-2020 (all <strong>p = 0.18–0.88</strong>), while Levene tests confirm highly significant post-2020 volatility expansion across every series (all <strong>p &lt; 0.0001</strong>).</li>
      </ul>
    </div>
  </section>

  <!-- ==================== PAGE 4: OBJECTIVE 3 - PHP CURRENCY ATTRIBUTION ==================== -->
  <section id="page4" class="page">
    <div class="section-header">
      <div>
        <h2>Objective 3: USD/PHP Currency Translation &amp; Attribution — Figure 3 (RQ3)</h2>
        <p>Multiplicative identity <code>(1 + R_PHP) = (1 + R_USD)(1 + R_FX)</code> with cross-checked USD/PHP FX series (prior close ₱49.04 glitch replacement) and named BSP 91-day T-Bill PHP risk-free rate.</p>
      </div>
      <div class="badge-strip" style="margin-bottom:0;">
        <span class="badge badge-audited">Nov 17, 2016 Glitch Corrected: ₱43.70 → ₱49.04</span>
        <span class="badge badge-info">PHP Rf = <span class="rfPhpLabel">3.89%</span> (BSP 91D T-Bill Mean)</span>
      </div>
    </div>

    <div class="grid-4" id="p4KpiGrid"></div>

    <div class="card" style="margin-bottom:18px;">
      <div class="card-title">Table 3: Currency Translation Effects &amp; Dual-Engine Return Attribution (Oct 3, 2016 – Sep 30, 2026)</div>
      <div class="card-sub">Compares USD CAGR (FRED DTB3 Rf = <span class="rfUsdLabel">2.43%</span>) against Compounded PHP CAGR (BSP 91D T-Bill Rf = <span class="rfPhpLabel">3.89%</span>) across all assets and daily ^GSPC.</div>
      <div class="table-scroll" style="max-height:none;">
        <table id="tblTable3"></table>
      </div>
    </div>

    <div class="grid-2">
      <div class="card">
        <div class="card-title">Figure 3A: USD/PHP Closing Exchange Rate After BSP Cross-Check &amp; Anomaly Correction</div>
        <div class="card-sub">BSP cross-check verified start/end/annual benchmarks, screened |r_t| &gt; 3% spikes, and aligned Manila–NY quotes (Nov 17, 2016 ₱43.70 glitch → ₱49.04; range ₱47.56–₱62.88; 4 NYSE sessions via LOCF).</div>
        <div class="chart-wrap"><canvas id="chartP4Fx"></canvas></div>
      </div>

      <div class="card">
        <div class="card-title">Figure 3B: 45/40/15 Portfolio — Base-100 PHP vs. USD Wealth</div>
        <div class="card-sub">Dual-engine compounding lifted 10-year wealth multiplier from 5.06x (USD) to 6.55x (PHP).</div>
        <div class="chart-legend" id="legP4Wealth"></div>
        <div class="chart-wrap"><canvas id="chartP4Wealth"></canvas></div>
      </div>

      <div class="card">
        <div class="card-title">Figure 3C: Translated PHP Per-Share Value (₱ Thousands)</div>
        <div class="card-sub">Daily USD closing prices translated at aligned USD/PHP closing exchange rates.</div>
        <div class="chart-legend" id="legP4Share"></div>
        <div class="chart-wrap"><canvas id="chartP4Share"></canvas></div>
      </div>

      <div class="card">
        <div class="card-title">Figure 3D: CAGR Return Decomposition (% / yr)</div>
        <div class="card-sub">Separates USD Equity CAGR from FX Attribution Spread (+298 to +311 bps/yr) and Total PHP CAGR.</div>
        <div class="chart-wrap"><canvas id="chartP4Decomp"></canvas></div>
      </div>
    </div>

    <div class="impact-box" style="border-left-color:var(--fx-color);">
      <span class="impact-tag">Key Analytical Insight — Objective 3 (RQ3)</span>
      <h3>Cross-Checked Peso Depreciation Added +298 to +311 bps/yr as a Secondary Compounding Engine—Not a Guaranteed Hedge</h3>
      <p>Following BSP cross-verification (start/end/annual benchmark reconciliation, multi-sigma return screening |r_t| &gt; 3%, and Manila–NY timestamp alignment), replacing the Nov 17, 2016 Yahoo feed anomaly (<strong>₱43.70 → ₱49.04</strong>) and imputing 4 NYSE sessions lacking same-day FX quotes via forward-only LOCF confirmed USD/PHP appreciation from <strong>₱48.27 to ₱62.52</strong> (<strong>+29.52%</strong> cumulative; <strong>2.62%</strong> FX CAGR) as a secondary return engine.</p>
      <ul>
        <li><strong>Dual-Engine Amplification:</strong> Under <code>(1 + R_PHP) = (1 + R_USD)(1 + R_FX)</code>, FX translation added <strong>+308 bps/yr</strong> to the 45/40/15 portfolio, lifting its CAGR from <strong>17.62% (USD)</strong> to <strong>20.70% (PHP)</strong>, its standard arithmetic PHP Sharpe ratio to <strong>0.70</strong> (vs. BSP <strong>3.89%</strong> 91-day T-Bill period mean), and its multiplier from <strong>5.06x to 6.55x</strong>.</li>
        <li><strong>Path-Dependent Caution:</strong> Exchange-rate translation slightly increased annualized portfolio volatility (<strong>24.71% → 26.09%</strong>) and remains macro-cycle dependent rather than a guaranteed future cushion.</li>
      </ul>
    </div>
  </section>

  <!-- ==================== PAGE 5: OBJECTIVE 4 - BACKTESTER & DCA ==================== -->
  <section id="page5" class="page">
    <div class="section-header">
      <div>
        <h2>Objective 4: Illustrative Portfolio Backtester, 2021–2026 Sub-Period Check &amp; DCA — Figure 4 (RQ4 &amp; H03)</h2>
        <p>Evaluate illustrative V / MA / AXP weights, test H03 against quarterly <code>sp500_benchmark</code>, check 2021–2026 sub-period robustness performance, and run Peso/USD DCA.</p>
      </div>
    </div>

    <div class="grid-2-1">
      <div class="card">
        <div class="card-title">
          <span>Figure 4A: Illustrative Portfolio Allocation &amp; Rebalancing Simulator</span>
          <button class="btn-action" onclick="resetPortfolio()">Reset to 45 / 40 / 15 Illustrative Baseline</button>
        </div>
        <div class="card-sub">Weights auto-normalize to 100%. The 45/40/15 weights are <strong>illustrative</strong> (not full-sample optimized) to guard against hindsight bias.</div>

        <div class="grid-3" style="margin-bottom:10px;">
          <div class="slider-group">
            <div class="slider-head"><span style="color:var(--v-color);">Visa (V)</span><span class="num" id="lblWv">45%</span></div>
            <input type="range" id="rngV" min="0" max="100" value="45" oninput="updateSim()">
          </div>
          <div class="slider-group">
            <div class="slider-head"><span style="color:var(--ma-color);">Mastercard (MA)</span><span class="num" id="lblWma">40%</span></div>
            <input type="range" id="rngMA" min="0" max="100" value="40" oninput="updateSim()">
          </div>
          <div class="slider-group">
            <div class="slider-head"><span style="color:var(--axp-color);">American Express (AXP)</span><span class="num" id="lblWaxp">15%</span></div>
            <input type="range" id="rngAXP" min="0" max="100" value="15" oninput="updateSim()">
          </div>
        </div>

        <div class="toolbar" style="margin-bottom:12px;">
          <label>Rebalancing:</label>
          <select id="selRebal" onchange="updateSim()">
            <option value="daily" selected>Daily Constant-Weight (Manuscript Baseline)</option>
            <option value="monthly">Monthly Rebalancing</option>
            <option value="quarterly">Quarterly Rebalancing</option>
            <option value="buyhold">Buy &amp; Hold (No Rebalancing)</option>
          </select>
          <span class="badge badge-info" id="normBadge">Normalized: 45.0% V / 40.0% MA / 15.0% AXP</span>
        </div>

        <div class="chart-legend" id="legP5Port"></div>
        <div class="chart-wrap"><canvas id="chartP5Port"></canvas></div>
      </div>

      <div class="card">
        <div class="card-title" style="align-items:flex-start;">
          <span>Full-Sample &amp; 2021–2026 Sub-Period Check</span>
          <span class="badge badge-info" id="p5CurBadge" style="padding:3px 8px;font-size:11px;white-space:nowrap;">USD (Rf = 2.43% | Daily DTB3)</span>
        </div>
        <div class="card-sub" id="p5SubRfSubtitle">Sub-period Sharpe ratios computed using daily FRED DTB3 risk-free rates.</div>
        <div id="p5SimStats"></div>
        <div class="callout" style="margin-top:8px; padding:8px 10px; font-size:10.8px; line-height:1.4;">
          <strong>Sub-Period Robustness (§4.5):</strong> Splitting at Jan 4, 2021 evaluates regime stability using the actual daily time-varying FRED <code>DTB3_t</code> risk-free rate series: <strong>2016–2020</strong> outperformed the S&amp;P 500 (<strong>28.25% vs. 13.91%</strong> CAGR; Sharpe <strong>0.99 vs. 0.69</strong>), whereas <strong>2021–2026</strong> trailed the S&amp;P 500 (<strong>10.33% vs. 13.18%</strong> CAGR; Sharpe <strong>0.41 vs. 0.64</strong>).
        </div>
      </div>
    </div>

    <div class="grid-2" style="margin-bottom:18px;">
      <div class="card">
        <div class="card-title">Figure 4B: H03 Quarterly Active Spread (Q1 2017–Q3 2026, N = 39)</div>
        <div class="card-sub">Quarterly <code>sp500_benchmark</code> used strictly here for paired test: Portfolio Quarterly Return − S&amp;P 500 Quarterly Return (%).</div>
        <div class="chart-wrap short"><canvas id="chartP5Spread"></canvas></div>
      </div>
      <div class="card">
        <div class="card-title">H03 Statistical Test Output (Portfolio vs. S&amp;P 500)</div>
        <div class="card-sub">Paired-samples t-test and Wilcoxon signed-rank test at α = 0.05 (computed live for active weights).</div>
        <div class="table-scroll" style="max-height:none;">
          <table id="tblH03Live"></table>
        </div>
      </div>
    </div>

    <div class="card">
      <div class="card-title">Figure 4C: Interactive Peso / USD Dollar-Cost Averaging (DCA) Simulator</div>
      <div class="card-sub">120 monthly deposits deployed on the first NYSE trading day of each month (Oct 2016–Sep 2026; excludes dividends/fees). Monthly Rebalance = ₱2,976,698 vs. Daily Constant-Weight = ₱3,016,940.</div>
      <div class="toolbar">
        <label>DCA Currency:</label>
        <select id="dcaCur" onchange="updateDCA()">
          <option value="PHP" selected>Philippine Peso (₱ PHP)</option>
          <option value="USD">US Dollar ($ USD)</option>
        </select>
        <label style="margin-left:8px;">Rebalancing:</label>
        <select id="dcaRebal" onchange="updateDCA()">
          <option value="monthly" selected>Monthly (Upon Deposit)</option>
          <option value="daily">Daily Constant-Weight</option>
        </select>
        <label style="margin-left:8px;">Initial Lump Sum:</label>
        <input type="number" id="dcaInit" value="0" min="0" step="1000" style="width:95px;" onchange="updateDCA()">
        <label style="margin-left:8px;">Monthly Deposit:</label>
        <input type="number" id="dcaMonthly" value="10000" min="100" step="500" style="width:100px;" onchange="updateDCA()">
        <button class="btn-action" onclick="setDCAPreset('PHP', 0, 10000)">₱10,000/mo</button>
        <button class="btn-action" onclick="setDCAPreset('USD', 0, 100)">$100/mo</button>
      </div>
      <div class="grid-4" id="dcaKpiGrid" style="margin-bottom:14px;"></div>
      <div class="chart-legend" id="legP5Dca"></div>
      <div class="chart-wrap"><canvas id="chartP5Dca"></canvas></div>
    </div>

    <div class="impact-box" style="border-left-color:var(--port-color);">
      <span class="impact-tag">Key Analytical Insight — Objective 4 (RQ4 &amp; H03, V4_8)</span>
      <h3>No Statistically Significant Quarterly Alpha Over S&amp;P 500 (H03 Retained)—Post-2020 Lag &amp; Rebalancing Sensitivity</h3>
      <p>Although the illustrative 45/40/15 portfolio averaged <strong>+1.12%/quarter</strong> above the S&amp;P 500 across 39 matched intervals (<strong>4.66%</strong> vs. <strong>3.54%</strong>), wide tracking dispersion (<strong>5.73%/quarter</strong>) prevented statistical significance (paired <strong>t(38) = 1.2212, p = 0.2295</strong>; exact Wilcoxon <strong>W = 293.0, p = 0.1801</strong> → <strong>Retain H03</strong>).</p>
      <ul>
        <li><strong>2016–2020 vs. 2021–2026 Sub-Period Robustness:</strong> Full-sample outperformance (<strong>5.06x vs. 3.54x</strong>) originated entirely in <strong>2016–2020</strong> (<strong>28.25% vs. 13.91%</strong> CAGR; daily-DTB3 Sharpe <strong>0.99 vs. 0.69</strong>), whereas <strong>2021–2026</strong> trailed the S&amp;P 500 (<strong>10.33% vs. 13.18%</strong> CAGR; daily-DTB3 Sharpe <strong>0.41 vs. 0.64</strong>).</li>
        <li><strong>DCA Rebalancing Sensitivity (120 Monthly Deposits):</strong> At ₱10,000/month (₱1.20M principal), monthly rebalancing reaches <strong>₱2,976,698</strong> (vs. S&amp;P 500 <strong>₱2,987,452</strong>, -₱10,754), whereas daily constant-weight rebalancing reaches <strong>₱3,016,940</strong> (+₱29,488).</li>
      </ul>
    </div>
  </section>

</main>

<footer class="repro-footer">
  <div><strong>Reproducibility Package:</strong> <a href="Manuscript_Final_V4_8.docx">Manuscript V4_8.docx</a> · <a href="YahooFinance_Daily_FX_and_Stocks_Oct2016_Sep2026_v2.xlsx">YahooFinance v2.xlsx</a> · <a href="Visa_Mastercard_Amex_40Q_Financials_v2.xlsx">40Q Financials v2.xlsx</a></div>
  <div>Mapúa University MBAN Capstone · Conditional Decision Support Only · FRED DTB3 (2.43%) &amp; BSP 91D (3.89%)</div>
</footer>

<script>
const DATA = #{data_json};

#{analytics_js}

// ==================== GLOBAL STATE ====================
const STATE = {
  page: 1,
  currency: 'USD',
  rfUsd: 0.0243, // FRED DTB3 daily U.S. 3-Month T-Bill 2016-2026 period mean (2.43%)
  rfPhp: 0.0389, // BSP 91-Day T-Bill 2016-2026 period mean (3.89%)
  finMode: 'quarterly',
  growthMode: 'qoq',
  subMetric: 'margin',
  p3Window: 'all',
  p3Scale: 'norm',
  simWeights: { v: 0.45, ma: 0.40, axp: 0.15 },
  rebalMode: 'daily',
  hiddenSeries: {}
};

function getActiveRf() {
  return STATE.currency === 'PHP' ? STATE.rfPhp : STATE.rfUsd;
}

const COLORS = {
  V: '#1a56db',
  MA: '#ea580c',
  AXP: '#0d9488',
  PORT: '#7c3aed',
  SP: '#475569',
  FX: '#059669',
  PRINC: '#94a3b8'
};

// Precompute base series from DATA.daily
const DATES = DATA.daily.map(r => r[0]);
const V_USD = DATA.daily.map(r => r[1]);
const MA_USD = DATA.daily.map(r => r[2]);
const AXP_USD = DATA.daily.map(r => r[3]);
const SP_USD = DATA.daily.map(r => r[4]);
const FX = DATA.daily.map(r => r[5]);
const DTB3_DEC = Array.isArray(DATA.dtb3) ? DATA.dtb3.map(v => v / 100) : null;
const V_PHP = DATA.daily.map(r => r[1] * r[5]);
const MA_PHP = DATA.daily.map(r => r[2] * r[5]);
const AXP_PHP = DATA.daily.map(r => r[3] * r[5]);
const SP_PHP = DATA.daily.map(r => r[4] * r[5]);

function calcReturns(arr) {
  const r = new Array(arr.length - 1);
  for (let i = 1; i < arr.length; i++) r[i - 1] = arr[i] / arr[i - 1] - 1;
  return r;
}

const RET_V_USD = calcReturns(V_USD);
const RET_MA_USD = calcReturns(MA_USD);
const RET_AXP_USD = calcReturns(AXP_USD);
const RET_SP_USD = calcReturns(SP_USD);
const RET_FX = calcReturns(FX);
const RET_V_PHP = calcReturns(V_PHP);
const RET_MA_PHP = calcReturns(MA_PHP);
const RET_AXP_PHP = calcReturns(AXP_PHP);
const RET_SP_PHP = calcReturns(SP_PHP);

const FULL_YEARS = daysBetween(DATES[0], DATES[DATES.length - 1]) / 365.25;

// ==================== FORMATTING HELPERS ====================
function fmtPct(v, dec = 2) { return (v * 100).toFixed(dec) + '%'; }
function fmtNum(v, dec = 2) { return Number(v).toLocaleString('en-US', { minimumFractionDigits: dec, maximumFractionDigits: dec }); }
function fmtCur(v, cur, dec = 2) {
  const sym = cur === 'PHP' ? '₱' : '$';
  return sym + fmtNum(v, dec);
}
function fmtPval(p) {
  if (p < 0.0001) return 'p < 0.0001';
  if (p < 0.001) return 'p < 0.001';
  return 'p = ' + p.toFixed(4);
}

// ==================== CHARTING ENGINE ====================
const CHART_REG = {};

function renderLegend(containerId, chartId, seriesList) {
  const el = document.getElementById(containerId);
  if (!el) return;
  el.innerHTML = seriesList.map(s => {
    const key = chartId + '::' + s.name;
    const muted = STATE.hiddenSeries[key] ? ' muted' : '';
    return `<span class="legend-item${muted}" onclick="toggleSeries('${chartId}','${s.name.replace(/'/g,"\\\\'")}','${containerId}')">
      <span class="legend-dot" style="background:${s.color};"></span>${s.name}
    </span>`;
  }).join('');
}

function toggleSeries(chartId, name, legendId) {
  const key = chartId + '::' + name;
  STATE.hiddenSeries[key] = !STATE.hiddenSeries[key];
  if (CHART_REG[chartId]) {
    renderLegend(legendId, chartId, CHART_REG[chartId].config.series);
    drawChartInstance(chartId);
  }
}

function setupChart(canvasId, config) {
  CHART_REG[canvasId] = { config, hoverIdx: null };
  const canvas = document.getElementById(canvasId);
  if (!canvas) return;
  if (!canvas.dataset.bound) {
    canvas.dataset.bound = '1';
    canvas.addEventListener('mousemove', e => handleChartHover(canvasId, e));
    canvas.addEventListener('mouseleave', () => {
      if (CHART_REG[canvasId]) CHART_REG[canvasId].hoverIdx = null;
      document.getElementById('tooltip').style.display = 'none';
      drawChartInstance(canvasId);
    });
  }
  drawChartInstance(canvasId);
}

function handleChartHover(canvasId, e) {
  const reg = CHART_REG[canvasId];
  if (!reg) return;
  const canvas = document.getElementById(canvasId);
  const rect = canvas.getBoundingClientRect();
  const mx = e.clientX - rect.left;
  const my = e.clientY - rect.top;
  const cfg = reg.config;
  const pad = cfg._pad;
  if (!pad) return;

  if (cfg.type === 'scatter') {
    let best = null, bestD = 26;
    cfg.points.forEach((pt, idx) => {
      const px = pad.xScale(pt.x), py = pad.yScale(pt.y);
      const d = Math.hypot(px - mx, py - my);
      if (d < bestD) { bestD = d; best = idx; }
    });
    const tt = document.getElementById('tooltip');
    if (best !== null) {
      const pt = cfg.points[best];
      tt.innerHTML = `<div class="tt-date">${pt.label}</div>
        <div class="tt-row"><span>Ann. Volatility:</span><b>${pt.x.toFixed(2)}%</b></div>
        <div class="tt-row"><span>Ann. Mean Return:</span><b>${pt.y.toFixed(2)}%</b></div>
        <div class="tt-row"><span>10-Yr CAGR:</span><b>${pt.cagr.toFixed(2)}%</b></div>
        <div class="tt-row"><span>Standard Sharpe:</span><b>${pt.sharpe.toFixed(2)}</b></div>`;
      tt.style.display = 'block';
      tt.style.left = Math.min(window.innerWidth - 210, e.clientX + 14) + 'px';
      tt.style.top = Math.max(10, e.clientY - 14) + 'px';
    } else {
      tt.style.display = 'none';
    }
    return;
  }

  const n = cfg.labels.length;
  const plotW = rect.width - pad.left - pad.right;
  if (mx < pad.left || mx > rect.width - pad.right || my < pad.top || my > rect.height - pad.bottom) {
    document.getElementById('tooltip').style.display = 'none';
    if (reg.hoverIdx !== null) { reg.hoverIdx = null; drawChartInstance(canvasId); }
    return;
  }
  const idx = Math.max(0, Math.min(n - 1, Math.round(((mx - pad.left) / plotW) * (n - 1))));
  if (reg.hoverIdx !== idx) {
    reg.hoverIdx = idx;
    drawChartInstance(canvasId);
  }
  const tt = document.getElementById('tooltip');
  let rowsHtml = '';
  const series = cfg.series || [];
  for (let s of series) {
    if (STATE.hiddenSeries[canvasId + '::' + s.name]) continue;
    const val = s.data[idx];
    const txt = (val === null || val === undefined || isNaN(val)) ? 'N/A' : cfg.formatY(val);
    rowsHtml += `<div class="tt-row"><span><span style="display:inline-block;width:8px;height:8px;border-radius:2px;background:${s.color};margin-right:5px;"></span>${s.name}</span><b>${txt}</b></div>`;
  }
  tt.innerHTML = `<div class="tt-date">${cfg.labels[idx]}</div>${rowsHtml}`;
  tt.style.display = 'block';
  tt.style.left = Math.min(window.innerWidth - 230, e.clientX + 14) + 'px';
  tt.style.top = Math.max(10, e.clientY - 20) + 'px';
}

function drawChartInstance(canvasId) {
  const reg = CHART_REG[canvasId];
  if (!reg) return;
  const canvas = document.getElementById(canvasId);
  if (!canvas || canvas.offsetParent === null) return;
  const dpr = window.devicePixelRatio || 1;
  const w = canvas.clientWidth, h = canvas.clientHeight;
  if (w === 0 || h === 0) return;
  canvas.width = w * dpr;
  canvas.height = h * dpr;
  const ctx = canvas.getContext('2d');
  ctx.scale(dpr, dpr);
  ctx.clearRect(0, 0, w, h);

  const cfg = reg.config;
  if (cfg.type === 'scatter') { drawScatter(ctx, w, h, cfg); return; }
  if (cfg.type === 'bar') { drawBar(ctx, w, h, cfg, reg.hoverIdx, canvasId); return; }
  drawLine(ctx, w, h, cfg, reg.hoverIdx, canvasId);
}

function niceBounds(minV, maxV, forceZero = false) {
  if (forceZero) { if (minV > 0) minV = 0; if (maxV < 0) maxV = 0; }
  if (minV === maxV) { minV -= 1; maxV += 1; }
  const span = maxV - minV;
  const pad = span * 0.08;
  return [forceZero && minV === 0 ? 0 : minV - pad, maxV + pad];
}

function computeNiceTicks(minV, maxV, targetCount = 5) {
  const span = maxV - minV;
  if (span <= 0) return [minV];
  const rawStep = span / targetCount;
  const mag = Math.pow(10, Math.floor(Math.log10(rawStep)));
  const norm = rawStep / mag;
  let step;
  if (norm <= 1.2) step = 1 * mag;
  else if (norm <= 2.2) step = 2 * mag;
  else if (norm <= 2.7) step = 2.5 * mag;
  else if (norm <= 5.5) step = 5 * mag;
  else step = 10 * mag;
  const start = Math.ceil(minV / step) * step;
  const ticks = [];
  for (let v = start; v <= maxV + step * 1e-6; v += step) {
    ticks.push(Math.round(v * 1e6) / 1e6);
  }
  return ticks;
}

function drawLine(ctx, w, h, cfg, hoverIdx, canvasId) {
  const pad = { left: 60, right: 32, top: 16, bottom: cfg.rotateX ? 38 : 28 };
  cfg._pad = pad;
  const plotW = w - pad.left - pad.right;
  const plotH = h - pad.top - pad.bottom;

  const activeSeries = cfg.series.filter(s => !STATE.hiddenSeries[canvasId + '::' + s.name]);
  let minV = Infinity, maxV = -Infinity;
  for (const s of activeSeries) {
    for (const v of s.data) {
      if (v !== null && v !== undefined && !isNaN(v)) {
        if (v < minV) minV = v;
        if (v > maxV) maxV = v;
      }
    }
  }
  if (!isFinite(minV)) { minV = 0; maxV = 100; }
  let [yMin, yMax] = cfg.yRange ? cfg.yRange : niceBounds(minV, maxV, cfg.forceZero);
  const yTicks = cfg.yTicks ? cfg.yTicks : computeNiceTicks(yMin, yMax, 5);
  const n = cfg.labels.length;
  const xOf = i => pad.left + (n <= 1 ? 0 : (i / (n - 1)) * plotW);
  const yOf = v => pad.top + (1 - (v - yMin) / (yMax - yMin)) * plotH;

  ctx.strokeStyle = '#e2e8f0';
  ctx.lineWidth = 1;
  ctx.font = '11px -apple-system, sans-serif';
  ctx.fillStyle = '#64748b';
  ctx.textAlign = 'right';
  for (const val of yTicks) {
    if (val < yMin - 1e-6 || val > yMax + 1e-6) continue;
    const y = yOf(val);
    ctx.beginPath(); ctx.moveTo(pad.left, y); ctx.lineTo(w - pad.right, y); ctx.stroke();
    ctx.fillText(cfg.formatY(val), pad.left - 7, y + 4);
  }

  if (yMin < 0 && yMax > 0) {
    ctx.save();
    ctx.strokeStyle = '#94a3b8';
    ctx.setLineDash([4, 4]);
    ctx.beginPath(); ctx.moveTo(pad.left, yOf(0)); ctx.lineTo(w - pad.right, yOf(0)); ctx.stroke();
    ctx.restore();
  }

  if (cfg.markers) {
    for (const m of cfg.markers) {
      const idx = cfg.labels.findIndex(d => d >= m.date);
      if (idx >= 0) {
        const x = xOf(idx);
        ctx.save();
        ctx.strokeStyle = m.color || 'rgba(220,38,38,0.45)';
        ctx.setLineDash([4, 3]);
        ctx.beginPath(); ctx.moveTo(x, pad.top); ctx.lineTo(x, h - pad.bottom); ctx.stroke();
        ctx.fillStyle = m.textColor || '#dc2626';
        ctx.font = 'bold 10px -apple-system, sans-serif';
        ctx.textAlign = 'left';
        ctx.fillText(m.label, Math.min(w - pad.right - 120, x + 4), pad.top + 11);
        ctx.restore();
      }
    }
  }

  // X-axis labels with guaranteed non-overlapping pixel spacing
  ctx.fillStyle = '#64748b';
  ctx.font = '11px -apple-system, sans-serif';
  const minGapPx = cfg.rotateX ? 70 : 74;
  let lastLabelX = -Infinity;
  const xStep = n <= 45 ? Math.max(4, Math.ceil(n / Math.max(2, Math.floor(plotW / minGapPx)))) : Math.max(1, Math.floor(n / 6));
  const tickIndices = [];
  for (let i = 0; i < n; i += xStep) {
    const px = xOf(i);
    if (px - lastLabelX >= minGapPx) {
      tickIndices.push(i);
      lastLabelX = px;
    }
  }
  if (n > 1 && xOf(n - 1) - lastLabelX >= minGapPx * 0.95) {
    tickIndices.push(n - 1);
  }
  for (const i of tickIndices) {
    const lbl = cfg.labels[i].slice(0, 7);
    const px = xOf(i);
    if (cfg.rotateX) {
      ctx.save();
      ctx.translate(px, h - pad.bottom + 10);
      ctx.rotate(-0.44); // ~ -25 deg
      ctx.textAlign = 'right';
      ctx.fillText(lbl, 4, 8);
      ctx.restore();
    } else {
      ctx.textAlign = i === n - 1 ? 'right' : (i === 0 ? 'left' : 'center');
      ctx.fillText(lbl, px, h - 8);
    }
  }

  for (const s of activeSeries) {
    ctx.save();
    ctx.strokeStyle = s.color;
    ctx.lineWidth = s.width || 2;
    if (s.dashed) ctx.setLineDash([5, 4]);
    ctx.beginPath();
    let started = false;
    for (let i = 0; i < n; i++) {
      const v = s.data[i];
      if (v === null || v === undefined || isNaN(v)) { started = false; continue; }
      const x = xOf(i), y = yOf(v);
      if (!started) { ctx.moveTo(x, y); started = true; } else ctx.lineTo(x, y);
    }
    ctx.stroke();
    ctx.restore();
  }

  if (hoverIdx !== null && hoverIdx >= 0 && hoverIdx < n) {
    const hx = xOf(hoverIdx);
    ctx.save();
    ctx.strokeStyle = 'rgba(15, 23, 42, 0.35)';
    ctx.lineWidth = 1;
    ctx.beginPath(); ctx.moveTo(hx, pad.top); ctx.lineTo(hx, h - pad.bottom); ctx.stroke();
    for (const s of activeSeries) {
      const v = s.data[hoverIdx];
      if (v !== null && v !== undefined && !isNaN(v)) {
        ctx.fillStyle = s.color;
        ctx.beginPath(); ctx.arc(hx, yOf(v), 4, 0, Math.PI * 2); ctx.fill();
        ctx.strokeStyle = '#fff'; ctx.lineWidth = 1.5; ctx.stroke();
      }
    }
    ctx.restore();
  }
}

function drawBar(ctx, w, h, cfg, hoverIdx, canvasId) {
  const pad = { left: 56, right: 16, top: 16, bottom: 30 };
  cfg._pad = pad;
  const plotW = w - pad.left - pad.right;
  const plotH = h - pad.top - pad.bottom;
  const activeSeries = cfg.series.filter(s => !STATE.hiddenSeries[canvasId + '::' + s.name]);
  const n = cfg.labels.length;

  let minV = 0, maxV = 0;
  for (const s of activeSeries) {
    for (const v of s.data) {
      if (v !== null && v !== undefined && !isNaN(v)) {
        if (v < minV) minV = v;
        if (v > maxV) maxV = v;
      }
    }
  }
  const [yMin, yMax] = niceBounds(minV, maxV, true);
  const yOf = v => pad.top + (1 - (v - yMin) / (yMax - yMin)) * plotH;
  const zeroY = yOf(0);

  ctx.strokeStyle = '#e2e8f0';
  ctx.lineWidth = 1;
  ctx.font = '11px -apple-system, sans-serif';
  ctx.fillStyle = '#64748b';
  ctx.textAlign = 'right';
  const yTicks = computeNiceTicks(yMin, yMax, 5);
  for (const val of yTicks) {
    if (val < yMin - 1e-6 || val > yMax + 1e-6) continue;
    const y = yOf(val);
    ctx.beginPath(); ctx.moveTo(pad.left, y); ctx.lineTo(w - pad.right, y); ctx.stroke();
    ctx.fillText(cfg.formatY(val), pad.left - 6, y + 4);
  }

  const groupW = plotW / n;
  const sCount = Math.max(1, activeSeries.length);
  const barW = Math.max(2, Math.min(28, (groupW * 0.78) / sCount));

  for (let i = 0; i < n; i++) {
    const gx = pad.left + i * groupW + (groupW - barW * sCount) / 2;
    activeSeries.forEach((s, si) => {
      const v = s.data[i];
      if (v === null || v === undefined || isNaN(v)) return;
      const bx = gx + si * barW;
      const by = yOf(v);
      const bh = Math.abs(zeroY - by);
      ctx.fillStyle = cfg.signedColor ? (v >= 0 ? '#059669' : '#dc2626') : s.color;
      ctx.globalAlpha = hoverIdx === i ? 1 : 0.88;
      ctx.fillRect(bx, Math.min(zeroY, by), Math.max(1.5, barW - 1), Math.max(1, bh));
    });
  }
  ctx.globalAlpha = 1;

  ctx.strokeStyle = '#64748b';
  ctx.beginPath(); ctx.moveTo(pad.left, zeroY); ctx.lineTo(w - pad.right, zeroY); ctx.stroke();

  ctx.fillStyle = '#64748b';
  ctx.textAlign = 'center';
  const xStep = Math.max(1, Math.ceil(n / 8));
  for (let i = 0; i < n; i += xStep) {
    ctx.fillText(cfg.labels[i], pad.left + (i + 0.5) * groupW, h - 8);
  }
}

function drawScatter(ctx, w, h, cfg) {
  const pad = { left: 54, right: 26, top: 24, bottom: 40 };
  const plotW = w - pad.left - pad.right;
  const plotH = h - pad.top - pad.bottom;

  const xs = cfg.points.map(p => p.x);
  const ys = cfg.points.map(p => p.y);
  const xMin = Math.max(0, Math.floor(Math.min(...xs) - 5));
  const xMax = Math.max(40, Math.ceil(Math.max(...xs) + 7));
  const yMin = Math.max(0, Math.floor(Math.min(...ys, cfg.rf * 100) - 3));
  const yMax = Math.ceil(Math.max(...ys) + 4);

  const xScale = x => pad.left + ((x - xMin) / (xMax - xMin)) * plotW;
  const yScale = y => pad.top + (1 - (y - yMin) / (yMax - yMin)) * plotH;
  cfg._pad = { xScale, yScale };

  ctx.strokeStyle = '#e2e8f0';
  ctx.lineWidth = 1;
  ctx.font = '11px -apple-system, sans-serif';
  ctx.fillStyle = '#64748b';

  ctx.textAlign = 'right';
  const yTicks = computeNiceTicks(yMin, yMax, 5);
  for (const val of yTicks) {
    if (val < yMin || val > yMax) continue;
    const y = yScale(val);
    ctx.beginPath(); ctx.moveTo(pad.left, y); ctx.lineTo(w - pad.right, y); ctx.stroke();
    ctx.fillText(val.toFixed(1) + '%', pad.left - 6, y + 4);
  }
  ctx.textAlign = 'center';
  const xTicks = computeNiceTicks(xMin, xMax, 5);
  for (const val of xTicks) {
    if (val < xMin || val > xMax) continue;
    const x = xScale(val);
    ctx.beginPath(); ctx.moveTo(x, pad.top); ctx.lineTo(x, h - pad.bottom); ctx.stroke();
    ctx.fillText(val.toFixed(0) + '%', x, h - 18);
  }
  ctx.fillText('Annualized Volatility (%)', pad.left + plotW / 2, h - 4);

  // Capital Allocation Line (Portfolio Sharpe slope from active Rf)
  ctx.save();
  ctx.strokeStyle = '#94a3b8';
  ctx.setLineDash([5, 4]);
  const rfPct = cfg.rf * 100;
  const calSr = typeof cfg.calSharpe === 'number' ? cfg.calSharpe : 0.68;
  const lineEndX = Math.min(xMax, (yMax - rfPct) / Math.max(0.05, calSr));
  ctx.beginPath();
  ctx.moveTo(xScale(xMin), yScale(rfPct + calSr * xMin));
  ctx.lineTo(xScale(lineEndX), yScale(rfPct + calSr * lineEndX));
  ctx.stroke();
  ctx.fillStyle = '#64748b';
  ctx.textAlign = 'right';
  ctx.fillText('Sharpe = ' + calSr.toFixed(2) + ' Line', xScale(lineEndX) - 4, yScale(rfPct + calSr * lineEndX) + 12);
  ctx.restore();

  // Explicit non-overlapping label positions for V, MA, AXP, 45/40/15, S&P 500
  const posMap = {
    'MA':       { dx: -4,  dy: -14, align: 'center' },
    'AXP':      { dx: 11,  dy: 4,   align: 'left' },
    '45/40/15': { dx: -12, dy: -2,  align: 'right' },
    'V':        { dx: 10,  dy: 14,  align: 'left' },
    'S&P 500':  { dx: 10,  dy: 12,  align: 'left' }
  };

  for (const pt of cfg.points) {
    const px = xScale(pt.x), py = yScale(pt.y);
    ctx.fillStyle = pt.color;
    ctx.beginPath();
    ctx.arc(px, py, pt.r || 7, 0, Math.PI * 2);
    ctx.fill();
    ctx.strokeStyle = '#fff';
    ctx.lineWidth = 2;
    ctx.stroke();

    const off = posMap[pt.short] || { dx: 10, dy: 4, align: 'left' };
    ctx.fillStyle = '#0f172a';
    ctx.font = 'bold 11.5px -apple-system, sans-serif';
    ctx.textAlign = off.align;
    ctx.fillText(pt.short + ' (' + pt.y.toFixed(1) + '%)', px + off.dx, py + off.dy);
  }
}

// ==================== GLOBAL CONTROLS & NAVIGATION ====================
function showPage(p) {
  STATE.page = p;
  document.querySelectorAll('.page').forEach((el, idx) => el.classList.toggle('active', idx + 1 === p));
  document.querySelectorAll('.nav-tab').forEach(btn => btn.classList.toggle('active', Number(btn.dataset.page) === p));
  renderActivePage();
}

function syncLabels() {
  const rfActive = getActiveRf();
  document.querySelectorAll('.curLabel').forEach(el => el.textContent = STATE.currency);
  document.querySelectorAll('.rfUsdLabel').forEach(el => el.textContent = (STATE.rfUsd * 100).toFixed(2) + '%');
  document.querySelectorAll('.rfPhpLabel').forEach(el => el.textContent = (STATE.rfPhp * 100).toFixed(2) + '%');
  document.querySelectorAll('.activeRfLabel').forEach(el => el.textContent = (rfActive * 100).toFixed(2) + '%');
  const b1 = document.getElementById('p1RfUsdBadge'); if (b1) b1.textContent = (STATE.rfUsd * 100).toFixed(2) + '%';
  const b2 = document.getElementById('p1RfPhpBadge'); if (b2) b2.textContent = (STATE.rfPhp * 100).toFixed(2) + '%';
}

function setCurrency(cur) {
  STATE.currency = cur;
  document.getElementById('btnUsd').classList.toggle('active', cur === 'USD');
  document.getElementById('btnPhp').classList.toggle('active', cur === 'PHP');
  syncLabels();
  renderAll();
}

function setRfUsd(val) {
  const num = parseFloat(val);
  STATE.rfUsd = isNaN(num) ? 0.0243 : Math.max(0, Math.min(0.25, num / 100));
  syncLabels();
  renderAll();
}

function setRfPhp(val) {
  const num = parseFloat(val);
  STATE.rfPhp = isNaN(num) ? 0.0389 : Math.max(0, Math.min(0.25, num / 100));
  syncLabels();
  renderAll();
}

function renderActivePage() {
  if (STATE.page === 1) renderPage1();
  else if (STATE.page === 2) renderPage2();
  else if (STATE.page === 3) renderPage3();
  else if (STATE.page === 4) renderPage4();
  else if (STATE.page === 5) renderPage5();
}

function renderAll() {
  syncLabels();
  renderPage1();
  renderPage2();
  renderPage3();
  renderPage4();
  renderPage5();
}

// ==================== PAGE 1: EXECUTIVE SYNTHESIS ====================
function renderPage1() {
  const cur = STATE.currency;
  const rfUsd = STATE.rfUsd, rfPhp = STATE.rfPhp;
  const activeRf = getActiveRf();
  const sim = simulatePortfolio(DATA.daily, { v: 0.45, ma: 0.40, axp: 0.15 }, 'daily', rfUsd, rfPhp);

  const assets = cur === 'USD' ? [
    { name: 'Visa Inc. (V)', c: COLORS.V, m: computeRiskMetrics(V_USD, RET_V_USD, FULL_YEARS, rfUsd), badge: 'Audited 10-K' },
    { name: 'Mastercard (MA)', c: COLORS.MA, m: computeRiskMetrics(MA_USD, RET_MA_USD, FULL_YEARS, rfUsd), badge: '2026 TTM' },
    { name: 'Amex (AXP)', c: COLORS.AXP, m: computeRiskMetrics(AXP_USD, RET_AXP_USD, FULL_YEARS, rfUsd), badge: '2026 TTM' },
    { name: '45/40/15 Portfolio', c: COLORS.PORT, m: sim.usdMetrics, badge: 'Illustrative' },
    { name: 'S&P 500 (^GSPC)', c: COLORS.SP, m: computeRiskMetrics(SP_USD, RET_SP_USD, FULL_YEARS, rfUsd), badge: 'Daily ^GSPC' }
  ] : [
    { name: 'Visa Inc. (V)', c: COLORS.V, m: computeRiskMetrics(V_PHP, RET_V_PHP, FULL_YEARS, rfPhp), badge: 'Audited + FX' },
    { name: 'Mastercard (MA)', c: COLORS.MA, m: computeRiskMetrics(MA_PHP, RET_MA_PHP, FULL_YEARS, rfPhp), badge: 'TTM + FX' },
    { name: 'Amex (AXP)', c: COLORS.AXP, m: computeRiskMetrics(AXP_PHP, RET_AXP_PHP, FULL_YEARS, rfPhp), badge: 'TTM + FX' },
    { name: '45/40/15 Portfolio', c: COLORS.PORT, m: sim.phpMetrics, badge: 'Illustrative + FX' },
    { name: 'S&P 500 (^GSPC)', c: COLORS.SP, m: computeRiskMetrics(SP_PHP, RET_SP_PHP, FULL_YEARS, rfPhp), badge: 'Daily + FX' }
  ];

  document.getElementById('p1CurBadge').textContent = cur === 'USD' ? `USD (Rf=${(rfUsd*100).toFixed(2)}% FRED DTB3)` : `PHP (Rf=${(rfPhp*100).toFixed(2)}% BSP 91D)`;
  document.getElementById('p1KpiGrid').innerHTML = assets.map(a => `
    <div class="kpi-card" style="border-top-color:${a.c};">
      <div class="kpi-label"><span>${a.name}</span><span style="font-size:10.5px;color:var(--text-subtle);">${a.badge}</span></div>
      <div class="kpi-value num">${fmtPct(a.m.cagr)} <span style="font-size:12px;font-weight:600;color:var(--text-subtle);">CAGR</span></div>
      <div class="kpi-meta num">
        <span>Vol: <b>${fmtPct(a.m.annVol)}</b></span>
        <span>Sharpe: <b>${a.m.sharpe.toFixed(2)}</b></span>
        <span>Max DD: <b class="neg">${fmtPct(a.m.mdd)}</b></span>
        <span>Mult: <b>${a.m.multiplier.toFixed(2)}x</b></span>
      </div>
    </div>
  `).join('');

  const norm = arr => arr.map(v => (v / arr[0]) * 100);
  const wealthSeries = cur === 'USD' ? [
    { name: 'Mastercard (MA)', color: COLORS.MA, data: norm(MA_USD) },
    { name: '45/40/15 Portfolio', color: COLORS.PORT, data: sim.portUsd, width: 2.6 },
    { name: 'Amex (AXP)', color: COLORS.AXP, data: norm(AXP_USD) },
    { name: 'Visa (V)', color: COLORS.V, data: norm(V_USD) },
    { name: 'S&P 500 (^GSPC)', color: COLORS.SP, data: norm(SP_USD), dashed: true }
  ] : [
    { name: 'Mastercard (MA)', color: COLORS.MA, data: norm(MA_PHP) },
    { name: '45/40/15 Portfolio', color: COLORS.PORT, data: sim.portPhp, width: 2.6 },
    { name: 'Amex (AXP)', color: COLORS.AXP, data: norm(AXP_PHP) },
    { name: 'Visa (V)', color: COLORS.V, data: norm(V_PHP) },
    { name: 'S&P 500 (^GSPC)', color: COLORS.SP, data: norm(SP_PHP), dashed: true }
  ];

  renderLegend('legP1Wealth', 'chartP1Wealth', wealthSeries);
  setupChart('chartP1Wealth', {
    type: 'line', labels: DATES, series: wealthSeries, forceZero: false,
    formatY: v => v.toFixed(0),
    markers: [{ date: '2020-03-23', label: 'COVID-19 Shock' }]
  });

  const portCalSr = cur === 'USD' ? sim.usdMetrics.sharpe : sim.phpMetrics.sharpe;
  const calEl = document.getElementById('fig5CalLabel');
  if (calEl) calEl.textContent = 'Sharpe = ' + portCalSr.toFixed(2);
  setupChart('chartP1Scatter', {
    type: 'scatter',
    rf: activeRf,
    calSharpe: portCalSr,
    points: assets.map((a, idx) => ({
      label: a.name,
      short: ['V', 'MA', 'AXP', '45/40/15', 'S&P 500'][idx],
      x: a.m.annVol * 100,
      y: a.m.annMean * 100,
      cagr: a.m.cagr * 100,
      sharpe: a.m.sharpe,
      color: a.c,
      r: idx === 3 ? 9 : 7
    }))
  });

  // Hypothesis Summary Table (with split H02a & H02b)
  const f = DATA.financials40Q;
  const vQoq = [], maQoq = [], axpQoq = [];
  for (let i = 1; i < f.length; i++) {
    vQoq.push((f[i].vRev / f[i - 1].vRev - 1) * 100);
    maQoq.push((f[i].maRev / f[i - 1].maRev - 1) * 100);
    axpQoq.push((f[i].axpRev / f[i - 1].axpRev - 1) * 100);
  }
  const h01Anova = oneWayAnova([vQoq, maQoq, axpQoq]);
  const h01Kw = kruskalWallis([vQoq, maQoq, axpQoq]);
  const h01Fr = friedmanTest([vQoq, maQoq, axpQoq]);
  const ptVM = pairedTTest(RET_V_USD, RET_MA_USD);
  const wVM = wilcoxonSignedRank(RET_V_USD, RET_MA_USD);
  const bVM = movingBlockBootstrap(RET_V_USD, RET_MA_USD, 1000, 20, 42);
  const pmVM = pitmanMorganTest(RET_V_USD, RET_MA_USD);
  const pmVA = pitmanMorganTest(RET_V_USD, RET_AXP_USD);
  const qTest = computeQuarterlyBenchmarkTest(DATA.daily, sim.portUsd, DATA.sp500Quarterly);

  document.getElementById('tblHypothesisSummary').innerHTML = `
    <thead>
      <tr>
        <th>Hypothesis</th>
        <th>Research Question</th>
        <th>Statistical Procedure</th>
        <th>Test Result (Live v2 Data)</th>
        <th>Decision (α = 0.05)</th>
      </tr>
    </thead>
    <tbody class="num">
      <tr>
        <td><b>H01</b></td>
        <td>RQ1 (Quarterly revenue growth, standardized AmEx)</td>
        <td>One-Way ANOVA, Kruskal-Wallis &amp; Friedman</td>
        <td>ANOVA F = ${h01Anova.f.toFixed(4)} (${fmtPval(h01Anova.p)}); KW H = ${h01Kw.h.toFixed(4)} (${fmtPval(h01Kw.p)}); Fr. χ² = ${h01Fr.chi2.toFixed(4)} (${fmtPval(h01Fr.p)})</td>
        <td><span class="badge badge-retain">Retain H01 (No significant difference)</span></td>
      </tr>
      <tr>
        <td><b>H02a</b></td>
        <td>RQ2 (Correlated daily mean returns, N=2,511)</td>
        <td>Paired t / Wilcoxon &amp; Block Bootstrap (L=20)</td>
        <td>V–MA paired t = ${ptVM.t.toFixed(4)} (${fmtPval(ptVM.p)}), W p = ${wVM.p.toFixed(4)}; Block CI [${bVM.meanCiLow.toFixed(2)}%, +${bVM.meanCiHigh.toFixed(2)}%]</td>
        <td><span class="badge badge-retain">Retain H02a (Daily means indistinguishable)</span></td>
      </tr>
      <tr>
        <td><b>H02b</b></td>
        <td>RQ2 (Correlated variances &amp; Pre/Post-2020 regime)</td>
        <td>Pitman–Morgan t(2509) &amp; Welch/Levene Regime Split</td>
        <td>Pitman–Morgan V–MA t = ${pmVM.t.toFixed(2)}, V–AXP t = ${pmVA.t.toFixed(2)} (all p &lt; 0.0001); Post-2020 vol F p &lt; 0.0001</td>
        <td><span class="badge badge-reject">Reject H02b (Variances &amp; regimes differ)</span></td>
      </tr>
      <tr>
        <td><b>H03</b></td>
        <td>RQ4 (45/40/15 Portfolio vs. Quarterly S&amp;P 500, N=39)</td>
        <td>Paired t-test &amp; Wilcoxon Signed-Rank</td>
        <td>t(${qTest.tRes.df}) = ${qTest.tRes.t.toFixed(4)} (${fmtPval(qTest.tRes.p)}); exact W = ${qTest.wRes.w.toFixed(1)} (${fmtPval(qTest.wRes.p)})</td>
        <td><span class="badge badge-retain">Retain H03 (No significant quarterly alpha)</span></td>
      </tr>
    </tbody>
  `;
}

// ==================== PAGE 2: OBJECTIVE 1 - FUNDAMENTAL RESILIENCE ====================
function setFinMode(m) {
  STATE.finMode = m;
  document.getElementById('btnQView').classList.toggle('active', m === 'quarterly');
  document.getElementById('btnAView').classList.toggle('active', m === 'annual');
  renderPage2();
}
function setGrowthMode(m) {
  STATE.growthMode = m;
  document.getElementById('btnQoq').classList.toggle('active', m === 'qoq');
  document.getElementById('btnYoy').classList.toggle('active', m === 'yoy');
  renderPage2();
}
function setSubMetric(m) {
  STATE.subMetric = m;
  document.getElementById('btnEpsMetric').classList.toggle('active', m === 'eps');
  document.getElementById('btnMarginMetric').classList.toggle('active', m === 'margin');
  renderPage2();
}

function renderPage2() {
  const f = DATA.financials40Q;
  const sum = arr => arr.reduce((a, b) => a + b, 0);
  const vCumRev = sum(f.map(q => q.vRev)), maCumRev = sum(f.map(q => q.maRev)), axpCumRev = sum(f.map(q => q.axpRev));
  const vCumNi = sum(f.map(q => q.vNi)), maCumNi = sum(f.map(q => q.maNi));
  const axpValid = f.filter(q => q.axpNi !== null);
  const axpCumNi = sum(axpValid.map(q => q.axpNi));
  const vMarginMean = mean(f.map(q => (q.vNi / q.vRev) * 100));
  const maMarginMean = mean(f.map(q => (q.maNi / q.maRev) * 100));
  const axpMarginMean = mean(axpValid.map(q => (q.axpNi / q.axpRev) * 100));
  const axpMarginAgg = (axpCumNi / axpCumRev) * 100;
  const last4 = f.slice(-4);
  const vTtmRev = sum(last4.map(q => q.vRev)), vTtmNi = sum(last4.map(q => q.vNi));
  const maTtmRev = sum(last4.map(q => q.maRev)), maTtmNi = sum(last4.map(q => q.maNi));
  const axpTtmRev = sum(last4.map(q => q.axpRev)), axpTtmNi = sum(last4.map(q => q.axpNi));

  document.getElementById('p2KpiGrid').innerHTML = `
    <div class="kpi-card" style="border-top-color:${COLORS.V};">
      <div class="kpi-label"><span>Visa Inc. (V) — Open-Loop</span><span class="badge badge-audited" style="padding:2px 6px;font-size:10.5px;">FY26 Audited 10-K</span></div>
      <div class="kpi-value num">$${vTtmRev.toFixed(3)}B <span style="font-size:12px;color:var(--text-subtle);">FY26 Rev</span></div>
      <div class="kpi-meta num">
        <span>FY26 NI: <b>$${vTtmNi.toFixed(3)}B</b></span>
        <span>40Q Rev: <b>$${vCumRev.toFixed(1)}B</b></span>
        <span>40Q NI: <b>$${vCumNi.toFixed(1)}B</b></span>
        <span>Mean Margin: <b>${vMarginMean.toFixed(2)}%</b></span>
      </div>
    </div>
    <div class="kpi-card" style="border-top-color:${COLORS.MA};">
      <div class="kpi-label"><span>Mastercard (MA) — Open-Loop</span><span class="badge badge-ttm" style="padding:2px 6px;font-size:10.5px;">2026 Unaudited TTM</span></div>
      <div class="kpi-value num">$${maTtmRev.toFixed(3)}B <span style="font-size:12px;color:var(--text-subtle);">TTM Rev</span></div>
      <div class="kpi-meta num">
        <span>TTM NI: <b>$${maTtmNi.toFixed(3)}B</b></span>
        <span>40Q Rev: <b>$${maCumRev.toFixed(1)}B</b></span>
        <span>40Q NI: <b>$${maCumNi.toFixed(1)}B</b></span>
        <span>Mean Margin: <b>${maMarginMean.toFixed(2)}%</b></span>
      </div>
    </div>
    <div class="kpi-card" style="border-top-color:${COLORS.AXP};">
      <div class="kpi-label"><span>American Express (AXP) — Closed-Loop</span><span class="badge badge-ttm" style="padding:2px 6px;font-size:10.5px;">2026 Unaudited TTM</span></div>
      <div class="kpi-value num">$${axpTtmRev.toFixed(3)}B <span style="font-size:12px;color:var(--text-subtle);">TTM Rev*</span></div>
      <div class="kpi-meta num">
        <span>TTM NI: <b>$${axpTtmNi.toFixed(3)}B</b></span>
        <span>40Q Rev*: <b>$${axpCumRev.toFixed(1)}B</b></span>
        <span>40Q NI: <b>$${axpCumNi.toFixed(2)}B</b></span>
        <span>Mean Margin: <b>${axpMarginMean.toFixed(2)}%</b></span>
      </div>
    </div>
  `;

  let labels, revSeries, niSeries, epsSeries, marginSeries;
  if (STATE.finMode === 'quarterly') {
    labels = f.map(q => q.date);
    revSeries = [
      { name: 'Visa (V)', color: COLORS.V, data: f.map(q => q.vRev) },
      { name: 'Mastercard (MA)', color: COLORS.MA, data: f.map(q => q.maRev) },
      { name: 'Amex (AXP Net Int. Exp.)', color: COLORS.AXP, data: f.map(q => q.axpRev) }
    ];
    niSeries = [
      { name: 'Visa (V)', color: COLORS.V, data: f.map(q => q.vNi) },
      { name: 'Mastercard (MA)', color: COLORS.MA, data: f.map(q => q.maNi) },
      { name: 'Amex (AXP)', color: COLORS.AXP, data: f.map(q => q.axpNi) }
    ];
    epsSeries = [
      { name: 'Visa (V)', color: COLORS.V, data: f.map(q => q.vEps) },
      { name: 'Mastercard (MA)', color: COLORS.MA, data: f.map(q => q.maEps) },
      { name: 'Amex (AXP)', color: COLORS.AXP, data: f.map(q => q.axpEps) }
    ];
    marginSeries = [
      { name: 'Visa (V)', color: COLORS.V, data: f.map(q => (q.vNi / q.vRev) * 100) },
      { name: 'Mastercard (MA)', color: COLORS.MA, data: f.map(q => (q.maNi / q.maRev) * 100) },
      { name: 'Amex (AXP)', color: COLORS.AXP, data: f.map(q => q.axpNi !== null ? (q.axpNi / q.axpRev) * 100 : null) }
    ];
  } else {
    const yrs = ['2017','2018','2019','2020','2021','2022','2023','2024','2025','2026 (TTM)'];
    labels = yrs;
    const agg = yr => yr.startsWith('2026') ? f.slice(-4) : f.filter(q => q.date.startsWith(yr));
    revSeries = [
      { name: 'Visa (V)', color: COLORS.V, data: yrs.map(y => sum(agg(y).map(q => q.vRev))) },
      { name: 'Mastercard (MA)', color: COLORS.MA, data: yrs.map(y => sum(agg(y).map(q => q.maRev))) },
      { name: 'Amex (AXP Net Int. Exp.)', color: COLORS.AXP, data: yrs.map(y => sum(agg(y).map(q => q.axpRev))) }
    ];
    niSeries = [
      { name: 'Visa (V)', color: COLORS.V, data: yrs.map(y => sum(agg(y).map(q => q.vNi))) },
      { name: 'Mastercard (MA)', color: COLORS.MA, data: yrs.map(y => sum(agg(y).map(q => q.maNi))) },
      { name: 'Amex (AXP)', color: COLORS.AXP, data: yrs.map(y => { const g = agg(y); return g.every(q => q.axpNi !== null) ? sum(g.map(q => q.axpNi)) : null; }) }
    ];
    epsSeries = [
      { name: 'Visa (V)', color: COLORS.V, data: yrs.map(y => sum(agg(y).map(q => q.vEps))) },
      { name: 'Mastercard (MA)', color: COLORS.MA, data: yrs.map(y => sum(agg(y).map(q => q.maEps))) },
      { name: 'Amex (AXP)', color: COLORS.AXP, data: yrs.map(y => sum(agg(y).map(q => q.axpEps))) }
    ];
    marginSeries = [
      { name: 'Visa (V)', color: COLORS.V, data: yrs.map(y => { const g = agg(y); return sum(g.map(q => q.vNi)) / sum(g.map(q => q.vRev)) * 100; }) },
      { name: 'Mastercard (MA)', color: COLORS.MA, data: yrs.map(y => { const g = agg(y); return sum(g.map(q => q.maNi)) / sum(g.map(q => q.maRev)) * 100; }) },
      { name: 'Amex (AXP)', color: COLORS.AXP, data: yrs.map(y => { const g = agg(y); return g.every(q => q.axpNi !== null) ? sum(g.map(q => q.axpNi)) / sum(g.map(q => q.axpRev)) * 100 : null; }) }
    ];
  }

  const chartType = STATE.finMode === 'annual' ? 'bar' : 'line';
  const rotQ = STATE.finMode === 'quarterly';
  renderLegend('legP2Rev', 'chartP2Rev', revSeries);
  setupChart('chartP2Rev', { type: chartType, labels, series: revSeries, forceZero: true, rotateX: rotQ, formatY: v => '$' + v.toFixed(1) + 'B' });

  renderLegend('legP2Ni', 'chartP2Ni', niSeries);
  setupChart('chartP2Ni', { type: chartType, labels, series: niSeries, forceZero: true, rotateX: rotQ, formatY: v => '$' + v.toFixed(1) + 'B' });

  const subSer = STATE.subMetric === 'eps' ? epsSeries : marginSeries;
  const subFmt = STATE.subMetric === 'eps' ? (v => '$' + v.toFixed(2)) : (v => v.toFixed(0) + '%');
  renderLegend('legP2Eps', 'chartP2Eps', subSer);
  setupChart('chartP2Eps', { type: chartType, labels, series: subSer, forceZero: false, rotateX: rotQ, formatY: subFmt });

  const vQoq = [], maQoq = [], axpQoq = [], qoqLabels = [];
  for (let i = 1; i < f.length; i++) {
    qoqLabels.push(f[i].date);
    vQoq.push((f[i].vRev / f[i - 1].vRev - 1) * 100);
    maQoq.push((f[i].maRev / f[i - 1].maRev - 1) * 100);
    axpQoq.push((f[i].axpRev / f[i - 1].axpRev - 1) * 100);
  }
  const vYoy = [], maYoy = [], axpYoy = [], yoyLabels = [];
  for (let i = 4; i < f.length; i++) {
    yoyLabels.push(f[i].date);
    vYoy.push((f[i].vRev / f[i - 4].vRev - 1) * 100);
    maYoy.push((f[i].maRev / f[i - 4].maRev - 1) * 100);
    axpYoy.push((f[i].axpRev / f[i - 4].axpRev - 1) * 100);
  }
  const gIsQoq = STATE.growthMode === 'qoq';
  document.getElementById('p2GrowthTitle').textContent = gIsQoq ? 'Figure 1D: Quarterly QoQ Revenue Growth (%)' : 'Figure 1D: Quarterly YoY Revenue Growth (%)';
  const gSeries = [
    { name: 'Visa (V)', color: COLORS.V, data: gIsQoq ? vQoq : vYoy },
    { name: 'Mastercard (MA)', color: COLORS.MA, data: gIsQoq ? maQoq : maYoy },
    { name: 'Amex (AXP)', color: COLORS.AXP, data: gIsQoq ? axpQoq : axpYoy }
  ];
  renderLegend('legP2Growth', 'chartP2Growth', gSeries);
  setupChart('chartP2Growth', {
    type: 'line',
    labels: gIsQoq ? qoqLabels : yoyLabels,
    series: gSeries,
    forceZero: false,
    rotateX: true,
    yRange: gIsQoq ? [-30, 22] : null,
    yTicks: gIsQoq ? [-30, -20, -10, 0, 10, 20] : null,
    formatY: v => v.toFixed(0) + '%'
  });

  const qoqA = oneWayAnova([vQoq, maQoq, axpQoq]);
  const qoqK = kruskalWallis([vQoq, maQoq, axpQoq]);
  const qoqF = friedmanTest([vQoq, maQoq, axpQoq]);
  const yoyA = oneWayAnova([vYoy, maYoy, axpYoy]);
  const yoyK = kruskalWallis([vYoy, maYoy, axpYoy]);
  const yoyF = friedmanTest([vYoy, maYoy, axpYoy]);
  const qoqPreCut = qoqLabels.findIndex(d => d >= '2020-01-01');
  const wRegV = welchTTest(vQoq.slice(0, qoqPreCut), vQoq.slice(qoqPreCut));
  const wRegMA = welchTTest(maQoq.slice(0, qoqPreCut), maQoq.slice(qoqPreCut));
  const wRegAXP = welchTTest(axpQoq.slice(0, qoqPreCut), axpQoq.slice(qoqPreCut));

  document.getElementById('tblObj1Summary').innerHTML = `
    <thead>
      <tr>
        <th>Empirical Dimension</th>
        <th class="r">Visa Inc. (V)</th>
        <th class="r">Mastercard (MA)</th>
        <th class="r">Amex (AXP)*</th>
        <th>Test Statistic (v2 Data)</th>
        <th>p-value</th>
        <th>Decision / Finding</th>
      </tr>
    </thead>
    <tbody class="num">
      <tr>
        <td>Mean QoQ Revenue Growth (N=39)</td>
        <td class="r">${mean(vQoq).toFixed(2)}%</td>
        <td class="r">${mean(maQoq).toFixed(2)}%</td>
        <td class="r">${mean(axpQoq).toFixed(2)}%</td>
        <td>ANOVA F = ${qoqA.f.toFixed(4)}</td>
        <td>${fmtPval(qoqA.p)}</td>
        <td><span class="badge badge-retain">Retain H01 (no sig. diff.)</span></td>
      </tr>
      <tr>
        <td>QoQ Growth Std. Dev. (σ)</td>
        <td class="r">${sdSample(vQoq).toFixed(2)}%</td>
        <td class="r">${sdSample(maQoq).toFixed(2)}%</td>
        <td class="r">${sdSample(axpQoq).toFixed(2)}%</td>
        <td>Kruskal-Wallis H = ${qoqK.h.toFixed(4)} | Friedman χ² = ${qoqF.chi2.toFixed(4)}</td>
        <td>${fmtPval(qoqK.p)} (KW); ${fmtPval(qoqF.p)} (Fr.)</td>
        <td><span class="badge badge-retain">Retain H01 (QoQ parity)</span></td>
      </tr>
      <tr>
        <td>Mean YoY Revenue Growth (N=36)</td>
        <td class="r">${mean(vYoy).toFixed(2)}%</td>
        <td class="r">${mean(maYoy).toFixed(2)}%</td>
        <td class="r">${mean(axpYoy).toFixed(2)}%</td>
        <td>ANOVA F = ${yoyA.f.toFixed(4)} | KW H = ${yoyK.h.toFixed(4)} | Fr. χ² = ${yoyF.chi2.toFixed(4)}</td>
        <td>${fmtPval(yoyA.p)} (F); ${fmtPval(yoyK.p)} (KW); ${fmtPval(yoyF.p)} (Fr.)</td>
        <td><span class="badge badge-retain">Retain H01 (ANOVA mean parity)</span></td>
      </tr>
      <tr>
        <td>40-Quarter Cumulative Revenue ($B)</td>
        <td class="r">$${vCumRev.toFixed(1)}B</td>
        <td class="r">$${maCumRev.toFixed(1)}B</td>
        <td class="r">$${axpCumRev.toFixed(1)}B</td>
        <td>Scale Comparison</td>
        <td>Descriptive</td>
        <td>All 40Q on SEC net-of-interest basis</td>
      </tr>
      <tr>
        <td>Mean Net Profit Margin (%)</td>
        <td class="r">${vMarginMean.toFixed(2)}%</td>
        <td class="r">${maMarginMean.toFixed(2)}%</td>
        <td class="r">${axpMarginMean.toFixed(2)}% (${axpMarginAgg.toFixed(2)}% agg.)</td>
        <td>Open-Loop vs. Closed-Loop</td>
        <td>Structural</td>
        <td>Open-loop ~3x margin vs. AXP</td>
      </tr>
      <tr>
        <td>FY2026 / TTM Revenue &amp; Net Income</td>
        <td class="r">$${vTtmRev.toFixed(3)}B / $${vTtmNi.toFixed(3)}B</td>
        <td class="r">$${maTtmRev.toFixed(3)}B / $${maTtmNi.toFixed(3)}B</td>
        <td class="r">$${axpTtmRev.toFixed(3)}B / $${axpTtmNi.toFixed(3)}B</td>
        <td>SEC Filing Basis</td>
        <td>Verified</td>
        <td>V FY26 Audited 10-K; MA/AXP 26 Unaudited TTM</td>
      </tr>
      <tr>
        <td>Pre-2020 vs. 2020–26 QoQ Growth (Welch t)</td>
        <td class="r">p = ${wRegV.p.toFixed(3)}</td>
        <td class="r">p = ${wRegMA.p.toFixed(3)}</td>
        <td class="r">p = ${wRegAXP.p.toFixed(3)}</td>
        <td>Fundamental Regime Check</td>
        <td>All p &gt; 0.66</td>
        <td>No significant top-line growth shift</td>
      </tr>
    </tbody>
  `;

  renderFinTable();
}

function renderFinTable() {
  const qStr = (document.getElementById('finSearch')?.value || '').trim().toLowerCase();
  const rows = DATA.financials40Q.slice().reverse().filter(q => !qStr || q.date.toLowerCase().includes(qStr));
  document.getElementById('tbl40Q').innerHTML = `
    <thead>
      <tr>
        <th>Quarter<br>End</th>
        <th class="r">V Rev<br>($B)</th><th class="r">V NI<br>($B)</th><th class="r">V EPS<br>($)</th>
        <th class="r">MA Rev<br>($B)</th><th class="r">MA NI<br>($B)</th><th class="r">MA EPS<br>($)</th>
        <th class="r">AXP Rev*<br>($B)</th><th class="r">AXP NI<br>($B)</th><th class="r">AXP EPS<br>($)</th>
        <th>SEC Audit<br>Status</th>
      </tr>
    </thead>
    <tbody class="num">
      ${rows.map(q => {
        const is2026 = q.date >= '2026-01-01';
        const badge = is2026
          ? '<span class="badge badge-ttm" style="padding:1px 6px;font-size:10.5px;">V 10-K | MA/AXP 10-Q</span>'
          : '<span class="badge badge-audited" style="padding:1px 6px;font-size:10.5px;">Audited (10-K/Q)</span>';
        return `<tr>
          <td><b>${q.date}</b></td>
          <td class="r">${q.vRev.toFixed(3)}</td><td class="r">${q.vNi.toFixed(3)}</td><td class="r">${q.vEps.toFixed(2)}</td>
          <td class="r">${q.maRev.toFixed(3)}</td><td class="r">${q.maNi.toFixed(3)}</td><td class="r">${q.maEps.toFixed(2)}</td>
          <td class="r">${q.axpRev.toFixed(3)}</td><td class="r">${q.axpNi !== null ? q.axpNi.toFixed(3) : '<span style="color:var(--text-subtle);">N/A</span>'}</td><td class="r">${q.axpEps.toFixed(2)}</td>
          <td>${badge}</td>
        </tr>`;
      }).join('')}
    </tbody>
  `;
}

// ==================== PAGE 3: OBJECTIVE 2 - USD RISK-RETURN ====================
function setRegimeWindow(win, btn) {
  STATE.p3Window = win;
  btn.parentElement.querySelectorAll('.btn-opt').forEach(b => b.classList.remove('active'));
  btn.classList.add('active');
  renderPage3();
}

function setP3Scale(sc) {
  STATE.p3Scale = sc;
  document.getElementById('btnP3Norm').classList.toggle('active', sc === 'norm');
  document.getElementById('btnP3Raw').classList.toggle('active', sc === 'raw');
  renderPage3();
}

function getWindowRange(win) {
  if (win === 'pre2020') return [0, DATES.findIndex(d => d >= '2020-01-01') - 1];
  if (win === 'covid') return [DATES.findIndex(d => d >= '2020-01-01'), DATES.findIndex(d => d >= '2021-01-01') - 1];
  if (win === 'post2020') return [DATES.findIndex(d => d >= '2020-01-01'), DATES.length - 1];
  if (win === 'holdout') return [DATES.findIndex(d => d >= '2021-01-04'), DATES.length - 1];
  return [0, DATES.length - 1];
}

function renderPage3() {
  const rfUsd = STATE.rfUsd, rfPhp = STATE.rfPhp;
  const [i0, i1] = getWindowRange(STATE.p3Window);
  const subDates = DATES.slice(i0, i1 + 1);
  const subYears = daysBetween(subDates[0], subDates[subDates.length - 1]) / 365.25;

  const subV = V_USD.slice(i0, i1 + 1), subMA = MA_USD.slice(i0, i1 + 1), subAXP = AXP_USD.slice(i0, i1 + 1), subSP = SP_USD.slice(i0, i1 + 1);
  const sim = simulatePortfolio(DATA.daily, { v: 0.45, ma: 0.40, axp: 0.15 }, 'daily', rfUsd, rfPhp, i0, i1);

  const mV = computeRiskMetrics(subV, calcReturns(subV), subYears, rfUsd);
  const mMA = computeRiskMetrics(subMA, calcReturns(subMA), subYears, rfUsd);
  const mAXP = computeRiskMetrics(subAXP, calcReturns(subAXP), subYears, rfUsd);
  const mPort = sim.usdMetrics;
  const mSP = computeRiskMetrics(subSP, calcReturns(subSP), subYears, rfUsd);

  const isFull = STATE.p3Window === 'all';
  const rowsData = [
    { name: 'Visa Inc. (V)', c: COLORS.V, m: mV, intra: isFull ? `$${DATA.ranges.V.intradayLow.toFixed(2)} / $${DATA.ranges.V.intradayHigh.toFixed(2)}` : '—', cur: '$' },
    { name: 'Mastercard (MA)', c: COLORS.MA, m: mMA, intra: isFull ? `$${DATA.ranges.MA.intradayLow.toFixed(2)} / $${DATA.ranges.MA.intradayHigh.toFixed(2)}` : '—', cur: '$' },
    { name: 'American Express (AXP)', c: COLORS.AXP, m: mAXP, intra: isFull ? `$${DATA.ranges.AXP.intradayLow.toFixed(2)} / $${DATA.ranges.AXP.intradayHigh.toFixed(2)}` : '—', cur: '$' },
    { name: '45/40/15 Portfolio (Illustrative)', c: COLORS.PORT, m: mPort, intra: 'Base = 100.00', cur: '' },
    { name: 'S&P 500 (^GSPC Daily)', c: COLORS.SP, m: mSP, intra: isFull ? `${fmtNum(DATA.ranges.GSPC.intradayLow)} / ${fmtNum(DATA.ranges.GSPC.intradayHigh)}` : '—', cur: '' }
  ];

  document.getElementById('tblTable2').innerHTML = `
    <thead>
      <tr>
        <th>Asset / Strategy</th>
        <th class="r">Start</th><th class="r">End</th><th class="r">Low<br>Close</th><th class="r">High<br>Close</th>
        <th class="r">USD<br>CAGR</th><th class="r">Ann.<br>Mean</th><th class="r">Ann.<br>Vol</th>
        <th class="r">Skew /<br>Ex. Kurt</th>
        <th class="r">Sharpe</th><th class="r">Sortino</th><th class="r">Max<br>DD</th>
      </tr>
    </thead>
    <tbody class="num">
      ${rowsData.map(r => `<tr>
        <td><span class="legend-dot" style="background:${r.c};margin-right:6px;"></span><b>${r.name}</b></td>
        <td class="r">${r.cur}${fmtNum(r.m.start)}</td>
        <td class="r">${r.cur}${fmtNum(r.m.end)}</td>
        <td class="r">${r.cur}${fmtNum(r.m.min)}</td>
        <td class="r">${r.cur}${fmtNum(r.m.max)}</td>
        <td class="r pos">${fmtPct(r.m.cagr)}</td>
        <td class="r">${fmtPct(r.m.annMean)}</td>
        <td class="r">${fmtPct(r.m.annVol)}</td>
        <td class="r" style="font-size:10.8px;color:var(--text-muted);">${r.m.skew.toFixed(2)} / ${r.m.exKurt.toFixed(1)}</td>
        <td class="r"><b>${r.m.sharpe.toFixed(2)}</b></td>
        <td class="r">${r.m.sortino.toFixed(2)}</td>
        <td class="r neg">${fmtPct(r.m.mdd)}</td>
      </tr>`).join('')}
    </tbody>
  `;

  const norm = arr => arr.map(v => (v / arr[0]) * 100);
  const isRaw = STATE.p3Scale === 'raw';
  document.getElementById('p3PriceTitle').textContent = isRaw ? 'Figure 2A: Split-Adjusted Daily Closing Prices ($ USD)' : 'Figure 2A: Base-100 USD Wealth Indexation';
  const pSeries = isRaw ? [
    { name: 'Visa (V)', color: COLORS.V, data: subV },
    { name: 'Mastercard (MA)', color: COLORS.MA, data: subMA },
    { name: 'Amex (AXP)', color: COLORS.AXP, data: subAXP }
  ] : [
    { name: 'Mastercard (MA)', color: COLORS.MA, data: norm(subMA) },
    { name: '45/40/15 Portfolio', color: COLORS.PORT, data: sim.portUsd, width: 2.5 },
    { name: 'Amex (AXP)', color: COLORS.AXP, data: norm(subAXP) },
    { name: 'Visa (V)', color: COLORS.V, data: norm(subV) },
    { name: 'S&P 500 (^GSPC Daily)', color: COLORS.SP, data: norm(subSP), dashed: true }
  ];
  renderLegend('legP3Price', 'chartP3Price', pSeries);
  setupChart('chartP3Price', {
    type: 'line', labels: subDates, series: pSeries, forceZero: false,
    formatY: v => isRaw ? '$' + v.toFixed(0) : v.toFixed(0),
    markers: [{ date: '2020-03-23', label: 'COVID-19 Shock' }]
  });

  const retDates = subDates.slice(1);
  const rVolSeries = [
    { name: 'Amex (AXP)', color: COLORS.AXP, data: computeRollingVol(calcReturns(subAXP), 90) },
    { name: 'Mastercard (MA)', color: COLORS.MA, data: computeRollingVol(calcReturns(subMA), 90) },
    { name: 'Visa (V)', color: COLORS.V, data: computeRollingVol(calcReturns(subV), 90) },
    { name: '45/40/15 Portfolio', color: COLORS.PORT, data: computeRollingVol(sim.portRetsUsd, 90), width: 2.4 },
    { name: 'S&P 500 (^GSPC Daily)', color: COLORS.SP, data: computeRollingVol(calcReturns(subSP), 90), dashed: true }
  ];
  renderLegend('legP3Vol', 'chartP3Vol', rVolSeries);
  setupChart('chartP3Vol', {
    type: 'line', labels: retDates, series: rVolSeries, forceZero: true,
    formatY: v => v.toFixed(1) + '%',
    markers: [{ date: '2020-03-23', label: 'AXP >90% Vol' }]
  });

  const ddSeries = [
    { name: 'Visa (V)', color: COLORS.V, data: mV.ddSeries.map(x => x * 100) },
    { name: 'Mastercard (MA)', color: COLORS.MA, data: mMA.ddSeries.map(x => x * 100) },
    { name: 'Amex (AXP)', color: COLORS.AXP, data: mAXP.ddSeries.map(x => x * 100) },
    { name: '45/40/15 Portfolio', color: COLORS.PORT, data: mPort.ddSeries.map(x => x * 100), width: 2.4 },
    { name: 'S&P 500 (^GSPC Daily)', color: COLORS.SP, data: mSP.ddSeries.map(x => x * 100), dashed: true }
  ];
  renderLegend('legP3DD', 'chartP3DD', ddSeries);
  setupChart('chartP3DD', {
    type: 'line', labels: subDates, series: ddSeries, forceZero: true,
    formatY: v => v.toFixed(1) + '%'
  });

  const fullSim = simulatePortfolio(DATA.daily, { v: 0.45, ma: 0.40, axp: 0.15 }, 'daily', rfUsd, rfPhp);
  const corrLabels = ['Visa (V)', 'Mastercard (MA)', 'Amex (AXP)', '45/40/15', 'S&P 500'];
  const corrArrs = [RET_V_USD, RET_MA_USD, RET_AXP_USD, fullSim.portRetsUsd, RET_SP_USD];
  let hmHtml = '<table class="heatmap-table num"><thead><tr><th></th>' + corrLabels.map(l => `<th>${l}</th>`).join('') + '</tr></thead><tbody>';
  for (let r = 0; r < 5; r++) {
    hmHtml += `<tr><th style="text-align:left;">${corrLabels[r]}</th>`;
    for (let c = 0; c < 5; c++) {
      const val = r === c ? 1.0 : pearson(corrArrs[r], corrArrs[c]);
      const alpha = Math.max(0.08, Math.min(0.85, (val - 0.5) * 1.6));
      const bg = r === c ? '#0f172a' : `rgba(26, 86, 219, ${alpha.toFixed(2)})`;
      const fg = (r === c || alpha > 0.45) ? '#ffffff' : '#0f172a';
      hmHtml += `<td style="background:${bg};color:${fg};">${val.toFixed(2)}</td>`;
    }
    hmHtml += '</tr>';
  }
  hmHtml += '</tbody></table>';
  document.getElementById('heatmapContainer').innerHTML = hmHtml;

  // H02a (Paired t + Wilcoxon + Moving-Block Bootstrap), H02b (Pitman-Morgan + Block Bootstrap), & Jobson-Korkie Sharpe test
  const ptVM = pairedTTest(RET_V_USD, RET_MA_USD);
  const ptVA = pairedTTest(RET_V_USD, RET_AXP_USD);
  const ptMA = pairedTTest(RET_MA_USD, RET_AXP_USD);
  const wVM = wilcoxonSignedRank(RET_V_USD, RET_MA_USD);
  const wVA = wilcoxonSignedRank(RET_V_USD, RET_AXP_USD);
  const wMA = wilcoxonSignedRank(RET_MA_USD, RET_AXP_USD);
  const bVM = movingBlockBootstrap(RET_V_USD, RET_MA_USD, 1000, 20, 42);
  const bVA = movingBlockBootstrap(RET_V_USD, RET_AXP_USD, 1000, 20, 42);
  const bMA = movingBlockBootstrap(RET_MA_USD, RET_AXP_USD, 1000, 20, 42);
  const pmVM = pitmanMorganTest(RET_V_USD, RET_MA_USD);
  const pmVA = pitmanMorganTest(RET_V_USD, RET_AXP_USD);
  const pmMA = pitmanMorganTest(RET_MA_USD, RET_AXP_USD);
  const jkPortSP = jobsonKorkieSharpeTest(fullSim.portRetsUsd, RET_SP_USD, rfUsd);
  const jkPortMA = jobsonKorkieSharpeTest(fullSim.portRetsUsd, RET_MA_USD, rfUsd);

  document.getElementById('tblH02Tests').innerHTML = `
    <thead><tr><th>Split Test / Comparison (N=2,511)</th><th>Statistic</th><th>Block Boot 95% CI (L=20)</th><th>p-value</th><th>Decision</th></tr></thead>
    <tbody class="num">
      <tr><td>H02a: V vs. MA (mean)</td><td>t(2510) = ${ptVM.t.toFixed(4)}</td><td>[${bVM.meanCiLow.toFixed(2)}%, +${bVM.meanCiHigh.toFixed(2)}%]</td><td>t ${ptVM.p.toFixed(4)}; W ${wVM.p.toFixed(4)}</td><td>Retain H02a</td></tr>
      <tr><td>H02a: V vs. AXP (mean)</td><td>t(2510) = ${ptVA.t.toFixed(4)}</td><td>[${bVA.meanCiLow.toFixed(2)}%, +${bVA.meanCiHigh.toFixed(2)}%]</td><td>t ${ptVA.p.toFixed(4)}; W ${wVA.p.toFixed(4)}</td><td>Retain H02a</td></tr>
      <tr><td>H02a: MA vs. AXP (mean)</td><td>t(2510) = ${ptMA.t.toFixed(4)}</td><td>[${bMA.meanCiLow.toFixed(2)}%, +${bMA.meanCiHigh.toFixed(2)}%]</td><td>t ${ptMA.p.toFixed(4)}; W ${wMA.p.toFixed(4)}</td><td>Retain H02a</td></tr>
      <tr><td><b>H02b: V vs. MA (var.)</b></td><td>PM t(2509) = ${pmVM.t.toFixed(2)}</td><td>[${bVM.volCiLow.toFixed(2)}%, ${bVM.volCiHigh.toFixed(2)}%] Δσ</td><td><b>${fmtPval(pmVM.p)}</b></td><td><span class="badge badge-reject">Reject H02b</span></td></tr>
      <tr><td><b>H02b: V vs. AXP (var.)</b></td><td>PM t(2509) = ${pmVA.t.toFixed(2)}</td><td>[${bVA.volCiLow.toFixed(2)}%, ${bVA.volCiHigh.toFixed(2)}%] Δσ</td><td><b>${fmtPval(pmVA.p)}</b></td><td><span class="badge badge-reject">Reject H02b</span></td></tr>
      <tr><td><b>H02b: MA vs. AXP (var.)</b></td><td>PM t(2509) = ${pmMA.t.toFixed(2)}</td><td>[${bMA.volCiLow.toFixed(2)}%, ${bMA.volCiHigh.toFixed(2)}%] Δσ</td><td><b>${fmtPval(pmMA.p)}</b></td><td><span class="badge badge-reject">Reject H02b</span></td></tr>
      <tr><td>Sharpe: 45/40/15 vs. S&amp;P 500</td><td>JK z = ${jkPortSP.z.toFixed(2)} (ΔSR=${jkPortSP.dSr>=0?'+':''}${jkPortSP.dSr.toFixed(2)})</td><td>[${jkPortSP.ciLow.toFixed(2)}, +${jkPortSP.ciHigh.toFixed(2)}]</td><td>${jkPortSP.p.toFixed(4)}</td><td>No sig. diff.</td></tr>
      <tr><td>Sharpe: 45/40/15 vs. MA</td><td>JK z = ${jkPortMA.z.toFixed(2)} (ΔSR=${jkPortMA.dSr>=0?'+':''}${jkPortMA.dSr.toFixed(2)})</td><td>[${jkPortMA.ciLow.toFixed(2)}, +${jkPortMA.ciHigh.toFixed(2)}]</td><td>${jkPortMA.p.toFixed(4)}</td><td>No sig. diff.</td></tr>
    </tbody>
  `;

  const cut = DATES.slice(1).findIndex(d => d >= '2020-01-01');
  const regAssets = [
    ['Visa (V)', RET_V_USD], ['Mastercard (MA)', RET_MA_USD], ['Amex (AXP)', RET_AXP_USD],
    ['45/40/15 Portfolio', fullSim.portRetsUsd], ['S&P 500 (^GSPC)', RET_SP_USD]
  ];
  document.getElementById('tblRegimeCheck').innerHTML = `
    <thead><tr><th>Asset</th><th class="r">Pre-2020<br>Mean / Vol</th><th class="r">2020–2026<br>Mean / Vol</th><th class="r">Welch t<br>(p-val)</th><th class="r">Levene F<br>(p-val)</th></tr></thead>
    <tbody class="num">
      ${regAssets.map(([nm, arr]) => {
        const g1 = arr.slice(0, cut), g2 = arr.slice(cut);
        const m1 = mean(g1) * 252 * 100, m2 = mean(g2) * 252 * 100;
        const v1 = sdSample(g1) * Math.sqrt(252) * 100;
        const v2 = sdSample(g2) * Math.sqrt(252) * 100;
        const wt = welchTTest(g1, g2);
        const lv = leveneMedian([g1, g2]);
        const lp = lv.p < 0.0001 ? '<0.0001' : lv.p.toFixed(4);
        return `<tr><td><b>${nm}</b></td><td class="r">${m1.toFixed(2)}% / ${v1.toFixed(2)}%</td><td class="r">${m2.toFixed(2)}% / ${v2.toFixed(2)}%</td><td class="r">${wt.t.toFixed(2)} (${wt.p.toFixed(2)})</td><td class="r">${lv.f.toFixed(2)} (${lp})</td></tr>`;
      }).join('')}
    </tbody>
  `;
}

// ==================== PAGE 4: OBJECTIVE 3 - PHP CURRENCY ATTRIBUTION ====================
function renderPage4() {
  const rfUsd = STATE.rfUsd, rfPhp = STATE.rfPhp;
  const fxCagr = Math.pow(FX[FX.length - 1] / FX[0], 1 / FULL_YEARS) - 1;
  const fxCum = FX[FX.length - 1] / FX[0] - 1;
  const sim = simulatePortfolio(DATA.daily, { v: 0.45, ma: 0.40, axp: 0.15 }, 'daily', rfUsd, rfPhp);

  const fxMin = Math.min(...FX), fxMax = Math.max(...FX);
  const portSpreadBps = Math.round((sim.phpMetrics.cagr - sim.usdMetrics.cagr) * 10000);

  document.getElementById('p4KpiGrid').innerHTML = `
    <div class="kpi-card" style="border-top-color:${COLORS.FX};">
      <div class="kpi-label">USD/PHP Exchange Rate</div>
      <div class="kpi-value num">₱${FX[0].toFixed(2)} → ₱${FX[FX.length-1].toFixed(2)}</div>
      <div class="kpi-meta num"><span>Cum. FX: <b class="pos">+${fmtPct(fxCum)}</b></span><span>FX CAGR: <b>${fmtPct(fxCagr)}</b></span></div>
    </div>
    <div class="kpi-card" style="border-top-color:${COLORS.FX};">
      <div class="kpi-label">BSP Cross-Checked FX Range</div>
      <div class="kpi-value num">₱${fxMin.toFixed(2)} – ₱${fxMax.toFixed(2)}</div>
      <div class="kpi-meta"><span>Nov 17, 2016: <b>₱49.04</b></span><span>LOCF: <b>4 NYSE Sessions</b></span></div>
    </div>
    <div class="kpi-card" style="border-top-color:${COLORS.PORT};">
      <div class="kpi-label">45/40/15 Portfolio PHP CAGR</div>
      <div class="kpi-value num">${fmtPct(sim.phpMetrics.cagr)}</div>
      <div class="kpi-meta num"><span>USD CAGR: <b>${fmtPct(sim.usdMetrics.cagr)}</b></span><span>FX Boost: <b class="pos">+${portSpreadBps} bps/yr</b></span></div>
    </div>
    <div class="kpi-card" style="border-top-color:${COLORS.PORT};">
      <div class="kpi-label">PHP Risk-Adj. (BSP ${(rfPhp*100).toFixed(2)}%)</div>
      <div class="kpi-value num">${sim.usdMetrics.multiplier.toFixed(2)}x → ${sim.phpMetrics.multiplier.toFixed(2)}x</div>
      <div class="kpi-meta num"><span>PHP Sharpe: <b>${sim.phpMetrics.sharpe.toFixed(2)}</b></span><span>PHP Sortino: <b>${sim.phpMetrics.sortino.toFixed(2)}</b></span></div>
    </div>
  `;

  const mV_u = computeRiskMetrics(V_USD, RET_V_USD, FULL_YEARS, rfUsd), mV_p = computeRiskMetrics(V_PHP, RET_V_PHP, FULL_YEARS, rfPhp);
  const mMA_u = computeRiskMetrics(MA_USD, RET_MA_USD, FULL_YEARS, rfUsd), mMA_p = computeRiskMetrics(MA_PHP, RET_MA_PHP, FULL_YEARS, rfPhp);
  const mAXP_u = computeRiskMetrics(AXP_USD, RET_AXP_USD, FULL_YEARS, rfUsd), mAXP_p = computeRiskMetrics(AXP_PHP, RET_AXP_PHP, FULL_YEARS, rfPhp);
  const mSP_u = computeRiskMetrics(SP_USD, RET_SP_USD, FULL_YEARS, rfUsd), mSP_p = computeRiskMetrics(SP_PHP, RET_SP_PHP, FULL_YEARS, rfPhp);

  const t3Rows = [
    ['Visa Inc. (NYSE: V)', COLORS.V, mV_u, mV_p],
    ['Mastercard Inc. (NYSE: MA)', COLORS.MA, mMA_u, mMA_p],
    ['American Express (NYSE: AXP)', COLORS.AXP, mAXP_u, mAXP_p],
    ['45/40/15 Portfolio (Illustrative)', COLORS.PORT, sim.usdMetrics, sim.phpMetrics],
    ['S&P 500 (^GSPC Daily)', COLORS.SP, mSP_u, mSP_p]
  ];

  document.getElementById('tblTable3').innerHTML = `
    <thead>
      <tr>
        <th>Asset / Portfolio Strategy</th>
        <th class="r">10-Yr USD<br>CAGR</th>
        <th class="r">USD/PHP<br>CAGR</th>
        <th class="r">Compounded<br>PHP CAGR</th>
        <th class="r">Annualized<br>FX Spread</th>
        <th class="r">USD<br>Sharpe</th>
        <th class="r">PHP<br>Sharpe</th>
        <th class="r">Mult.<br>(USD → PHP)</th>
      </tr>
    </thead>
    <tbody class="num">
      ${t3Rows.map(([nm, c, mu, mp]) => {
        const bps = Math.round((mp.cagr - mu.cagr) * 10000);
        return `<tr>
          <td><span class="legend-dot" style="background:${c};margin-right:6px;"></span><b>${nm}</b></td>
          <td class="r">${fmtPct(mu.cagr)}</td>
          <td class="r">${fmtPct(fxCagr)}</td>
          <td class="r pos"><b>${fmtPct(mp.cagr)}</b></td>
          <td class="r pos">+${bps} bps/yr</td>
          <td class="r">${mu.sharpe.toFixed(2)}</td>
          <td class="r"><b>${mp.sharpe.toFixed(2)}</b></td>
          <td class="r">${mu.multiplier.toFixed(2)}x → <b>${mp.multiplier.toFixed(2)}x</b></td>
        </tr>`;
      }).join('')}
    </tbody>
  `;

  setupChart('chartP4Fx', {
    type: 'line', labels: DATES,
    series: [{ name: 'USD/PHP Spot (BSP Cross-Checked)', color: COLORS.FX, data: FX, width: 2 }],
    forceZero: false, formatY: v => '₱' + v.toFixed(2),
    markers: [{ date: '2016-11-17', label: 'Nov 17, 2016 Fixed (₱49.04)', color: 'rgba(5,150,105,0.55)', textColor: '#047857' }]
  });

  const p4WealthSer = [
    { name: '45/40/15 (PHP)', color: COLORS.PORT, data: sim.portPhp, width: 2.5 },
    { name: '45/40/15 (USD)', color: COLORS.V, data: sim.portUsd, dashed: true }
  ];
  renderLegend('legP4Wealth', 'chartP4Wealth', p4WealthSer);
  setupChart('chartP4Wealth', {
    type: 'line', labels: DATES, series: p4WealthSer,
    forceZero: false, formatY: v => v.toFixed(0)
  });

  const p4ShareSer = [
    { name: 'Mastercard (₱)', color: COLORS.MA, data: MA_PHP.map(v => v / 1000) },
    { name: 'Visa (₱)', color: COLORS.V, data: V_PHP.map(v => v / 1000) },
    { name: 'Amex (₱)', color: COLORS.AXP, data: AXP_PHP.map(v => v / 1000) }
  ];
  renderLegend('legP4Share', 'chartP4Share', p4ShareSer);
  setupChart('chartP4Share', {
    type: 'line', labels: DATES, series: p4ShareSer,
    forceZero: true, formatY: v => '₱' + v.toFixed(1) + 'k'
  });

  setupChart('chartP4Decomp', {
    type: 'bar',
    labels: ['Visa (V)', 'Mastercard (MA)', 'Amex (AXP)', '45/40/15', 'S&P 500'],
    series: [
      { name: 'USD Equity CAGR (%)', color: COLORS.V, data: t3Rows.map(r => r[2].cagr * 100) },
      { name: 'FX Attribution Spread (%)', color: COLORS.FX, data: t3Rows.map(r => (r[3].cagr - r[2].cagr) * 100) },
      { name: 'Total PHP CAGR (%)', color: COLORS.PORT, data: t3Rows.map(r => r[3].cagr * 100) }
    ],
    formatY: v => v.toFixed(1) + '%'
  });
}

// ==================== PAGE 5: OBJECTIVE 4 - BACKTESTER & DCA ====================
function resetPortfolio() {
  document.getElementById('rngV').value = 45;
  document.getElementById('rngMA').value = 40;
  document.getElementById('rngAXP').value = 15;
  document.getElementById('selRebal').value = 'daily';
  updateSim();
}

function getNormalizedWeights() {
  const rv = Number(document.getElementById('rngV').value);
  const rma = Number(document.getElementById('rngMA').value);
  const raxp = Number(document.getElementById('rngAXP').value);
  const tot = rv + rma + raxp;
  if (tot <= 0) return { v: 0.45, ma: 0.40, axp: 0.15, rawV: 45, rawMA: 40, rawAXP: 15 };
  return { v: rv / tot, ma: rma / tot, axp: raxp / tot, rawV: rv, rawMA: rma, rawAXP: raxp };
}

function updateSim() {
  renderPage5();
}

function setDCAPreset(cur, initAmt, monthlyAmt) {
  document.getElementById('dcaCur').value = cur;
  document.getElementById('dcaInit').value = initAmt;
  document.getElementById('dcaMonthly').value = monthlyAmt;
  updateDCA();
}

function renderPage5() {
  const w = getNormalizedWeights();
  const rebal = document.getElementById('selRebal').value;
  const cur = STATE.currency;
  const rfUsd = STATE.rfUsd, rfPhp = STATE.rfPhp;
  const activeRf = getActiveRf();

  document.getElementById('lblWv').textContent = w.rawV + '%';
  document.getElementById('lblWma').textContent = w.rawMA + '%';
  document.getElementById('lblWaxp').textContent = w.rawAXP + '%';
  document.getElementById('normBadge').textContent = `Normalized: ${(w.v*100).toFixed(1)}% V / ${(w.ma*100).toFixed(1)}% MA / ${(w.axp*100).toFixed(1)}% AXP`;
  const p5Badge = document.getElementById('p5CurBadge');
  if (p5Badge) p5Badge.textContent = cur === 'USD' ? `USD (Rf = ${(activeRf*100).toFixed(2)}% | Daily DTB3)` : `PHP (Rf = ${(activeRf*100).toFixed(2)}%)`;
  const p5Sub = document.getElementById('p5SubRfSubtitle');
  if (p5Sub) p5Sub.textContent = cur === 'USD'
    ? 'Sub-period Sharpe ratios computed using daily FRED DTB3 risk-free rates.'
    : `Sub-period Sharpe ratios computed using BSP 91-Day T-Bill rate (${(rfPhp*100).toFixed(2)}%).`;

  const sim = simulatePortfolio(DATA.daily, w, rebal, rfUsd, rfPhp);
  const mPort = cur === 'USD' ? sim.usdMetrics : sim.phpMetrics;
  const spArr = cur === 'USD' ? SP_USD : SP_PHP;
  const spRet = cur === 'USD' ? RET_SP_USD : RET_SP_PHP;
  const mSP = computeRiskMetrics(spArr, spRet, FULL_YEARS, activeRf);

  const devEnd = DATES.reduce((acc, d, i) => d <= '2020-12-31' ? i : acc, 0);
  const subRfUsd = DTB3_DEC || rfUsd;
  const devSubRf = cur === 'USD' ? (Array.isArray(subRfUsd) ? subRfUsd.slice(1, devEnd + 1) : rfUsd) : rfPhp;
  const holdSubRf = cur === 'USD' ? (Array.isArray(subRfUsd) ? subRfUsd.slice(devEnd + 1) : rfUsd) : rfPhp;
  const devSim = simulatePortfolio(DATA.daily, w, rebal, subRfUsd, rfPhp, 0, devEnd);
  const holdSim = simulatePortfolio(DATA.daily, w, rebal, subRfUsd, rfPhp, devEnd, DATES.length - 1);
  const devSP = computeRiskMetrics(spArr.slice(0, devEnd + 1), calcReturns(spArr.slice(0, devEnd + 1)), devSim.years, devSubRf);
  const holdSP = computeRiskMetrics(spArr.slice(devEnd), calcReturns(spArr.slice(devEnd)), holdSim.years, holdSubRf);
  const devPortM = cur === 'USD' ? devSim.usdMetrics : devSim.phpMetrics;
  const holdPortM = cur === 'USD' ? holdSim.usdMetrics : holdSim.phpMetrics;

  const isDefaultBaseline = cur === 'USD' && rebal === 'daily' && Math.abs(w.v - 0.45) < 1e-4 && Math.abs(w.ma - 0.40) < 1e-4 && Math.abs(w.axp - 0.15) < 1e-4 && Math.abs(rfUsd - 0.0243) < 1e-4;
  const dtbNote = (txt) => isDefaultBaseline ? ` <span style="color:var(--text-subtle);font-size:9.5px;">(${txt})</span>` : '';
  const tblHdrRf = cur === 'USD' ? `Rf=${(rfUsd*100).toFixed(2)}% | Sub DTB3<sub>t</sub>` : `Rf=${(rfPhp*100).toFixed(2)}%`;
  const subTitleAttr = cur === 'USD' ? ' title="Sharpe computed using actual daily time-varying FRED DTB3 risk-free rates"' : '';

  document.getElementById('p5SimStats').innerHTML = `
    <div class="table-scroll" style="max-height:none; overflow:visible;">
      <table class="table-mini">
        <thead><tr><th>Metric (${cur}, ${tblHdrRf})</th><th class="r">Portfolio</th><th class="r">S&amp;P 500</th></tr></thead>
        <tbody class="num">
          <tr><td>10-Yr CAGR (Geometric)</td><td class="r pos"><b>${fmtPct(mPort.cagr)}</b></td><td class="r">${fmtPct(mSP.cagr)}</td></tr>
          <tr><td>Ann. Mean Return (Arith.)</td><td class="r">${fmtPct(mPort.annMean)}</td><td class="r">${fmtPct(mSP.annMean)}</td></tr>
          <tr><td>Annualized Volatility</td><td class="r">${fmtPct(mPort.annVol)}</td><td class="r">${fmtPct(mSP.annVol)}</td></tr>
          <tr><td>Downside Deviation</td><td class="r">${fmtPct(mPort.downVol)}</td><td class="r">${fmtPct(mSP.downVol)}</td></tr>
          <tr><td>Standard Sharpe Ratio</td><td class="r"><b>${mPort.sharpe.toFixed(2)}</b></td><td class="r">${mSP.sharpe.toFixed(2)}</td></tr>
          <tr><td>Standard Sortino Ratio</td><td class="r">${mPort.sortino.toFixed(2)}${dtbNote('0.98 DTB3<sub>t</sub>')}</td><td class="r">${mSP.sortino.toFixed(2)}</td></tr>
          <tr><td>Maximum Drawdown</td><td class="r neg">${fmtPct(mPort.mdd)}</td><td class="r neg">${fmtPct(mSP.mdd)}</td></tr>
          <tr><td>Wealth Multiplier</td><td class="r"><b>${mPort.multiplier.toFixed(2)}x</b></td><td class="r">${mSP.multiplier.toFixed(2)}x</td></tr>
          <tr style="background:#f8fafc;"${subTitleAttr}><td>2016–2020 CAGR / Sharpe</td><td class="r">${fmtPct(devPortM.cagr)} / <b>${devPortM.sharpe.toFixed(2)}</b></td><td class="r">${fmtPct(devSP.cagr)} / ${devSP.sharpe.toFixed(2)}</td></tr>
          <tr style="background:#f8fafc;"${subTitleAttr}><td>2021–2026 CAGR / Sharpe</td><td class="r">${fmtPct(holdPortM.cagr)} / <b>${holdPortM.sharpe.toFixed(2)}</b></td><td class="r">${fmtPct(holdSP.cagr)} / ${holdSP.sharpe.toFixed(2)}</td></tr>
        </tbody>
      </table>
    </div>
  `;

  const norm = arr => arr.map(v => (v / arr[0]) * 100);
  const p5Ser = [
    { name: 'Illustrative Payment Portfolio', color: COLORS.PORT, data: cur === 'USD' ? sim.portUsd : sim.portPhp, width: 2.5 },
    { name: 'S&P 500 (^GSPC Daily)', color: COLORS.SP, data: norm(spArr), dashed: true }
  ];
  renderLegend('legP5Port', 'chartP5Port', p5Ser);
  setupChart('chartP5Port', {
    type: 'line', labels: DATES, series: p5Ser, forceZero: false,
    formatY: v => v.toFixed(0),
    markers: [{ date: '2021-01-04', label: '2021 Sub-Period Start' }]
  });

  const qTest = computeQuarterlyBenchmarkTest(DATA.daily, sim.portUsd, DATA.sp500Quarterly);
  setupChart('chartP5Spread', {
    type: 'bar',
    labels: qTest.labels.map(d => d.slice(0, 7)),
    series: [{ name: 'Active Spread (%)', color: COLORS.PORT, data: qTest.spreads }],
    signedColor: true,
    formatY: v => (v >= 0 ? '+' : '') + v.toFixed(1) + '%'
  });

  const decisionH03 = qTest.tRes.p < 0.05
    ? '<span class="badge badge-reject">Reject H03 (Significant difference at α=0.05)</span>'
    : '<span class="badge badge-retain">Retain H03 (No significant alpha over S&amp;P 500)</span>';

  document.getElementById('tblH03Live').innerHTML = `
    <thead><tr><th>H03 Benchmark Metric (USD, Q1 2017–Q3 2026)</th><th class="r">Value</th></tr></thead>
    <tbody class="num">
      <tr><td>Portfolio Mean Quarterly Return (N=39)</td><td class="r">${qTest.meanPortQ.toFixed(2)}%</td></tr>
      <tr><td>S&amp;P 500 Mean Quarterly Return (N=39)</td><td class="r">${qTest.meanSpQ.toFixed(2)}%</td></tr>
      <tr><td>Mean Active Spread (Portfolio − S&amp;P 500)</td><td class="r ${qTest.tRes.meanDiff>=0?'pos':'neg'}">${qTest.tRes.meanDiff>=0?'+':''}${qTest.tRes.meanDiff.toFixed(2)}% / qtr</td></tr>
      <tr><td>Quarterly Tracking Standard Deviation</td><td class="r">${qTest.tRes.sdDiff.toFixed(2)}%</td></tr>
      <tr><td>Paired-Samples t-test (df = ${qTest.tRes.df})</td><td class="r">t = ${qTest.tRes.t.toFixed(4)} (${fmtPval(qTest.tRes.p)})</td></tr>
      <tr><td>Wilcoxon Signed-Rank Test (Exact)</td><td class="r">W = ${qTest.wRes.w.toFixed(1)} (exact ${fmtPval(qTest.wRes.p)}; approx ${fmtPval(qTest.wRes.pApprox)})</td></tr>
      <tr><td>Formal Hypothesis Decision (α = 0.05)</td><td class="r">${decisionH03}</td></tr>
    </tbody>
  `;

  updateDCA();
}

function updateDCA() {
  const w = getNormalizedWeights();
  const dcaCur = document.getElementById('dcaCur').value;
  const dcaRebal = document.getElementById('dcaRebal') ? document.getElementById('dcaRebal').value : 'monthly';
  const initAmt = Math.max(0, Number(document.getElementById('dcaInit').value) || 0);
  const monthlyAmt = Math.max(0, Number(document.getElementById('dcaMonthly').value) || 0);
  const res = runDCASimulation(DATA.daily, w, dcaCur, initAmt, monthlyAmt, dcaRebal);

  document.getElementById('dcaKpiGrid').innerHTML = `
    <div class="kpi-card" style="border-top-color:var(--sp-color);">
      <div class="kpi-label">Total Principal Contributed</div>
      <div class="kpi-value num">${fmtCur(res.contributed, dcaCur, 0)}</div>
      <div class="kpi-meta"><span><b>${res.deposits}</b> Monthly Deposits</span><span>Rebal: <b>${dcaRebal}</b></span></div>
    </div>
    <div class="kpi-card" style="border-top-color:${COLORS.PORT};">
      <div class="kpi-label">Payment Portfolio Final Value</div>
      <div class="kpi-value num">${fmtCur(res.portFinal, dcaCur, 0)}</div>
      <div class="kpi-meta num"><span>Investment Gain: <b class="pos">+${fmtCur(res.portGain, dcaCur, 0)}</b></span><span>ROI: <b class="pos">+${res.portRoi.toFixed(1)}%</b></span></div>
    </div>
    <div class="kpi-card" style="border-top-color:${COLORS.SP};">
      <div class="kpi-label">S&amp;P 500 (^GSPC) Final Value</div>
      <div class="kpi-value num">${fmtCur(res.spFinal, dcaCur, 0)}</div>
      <div class="kpi-meta num"><span>Investment Gain: <b class="pos">+${fmtCur(res.spGain, dcaCur, 0)}</b></span><span>ROI: <b class="pos">+${res.spRoi.toFixed(1)}%</b></span></div>
    </div>
    <div class="kpi-card" style="border-top-color:${res.portFinal >= res.spFinal ? COLORS.FX : COLORS.WARN};">
      <div class="kpi-label">DCA Spread (Port − S&amp;P 500)</div>
      <div class="kpi-value num ${res.portFinal >= res.spFinal ? 'pos' : 'neg'}">${res.portFinal >= res.spFinal ? '+' : ''}${fmtCur(res.portFinal - res.spFinal, dcaCur, 0)}</div>
      <div class="kpi-meta num"><span>Port Mult: <b>${(res.portFinal/res.contributed).toFixed(2)}x</b></span><span>S&amp;P Mult: <b>${(res.spFinal/res.contributed).toFixed(2)}x</b></span></div>
    </div>
  `;

  const dcaSer = [
    { name: 'Payment Portfolio Value', color: COLORS.PORT, data: res.history.map(h => h.portVal), width: 2.5 },
    { name: 'S&P 500 (^GSPC) Value', color: COLORS.SP, data: res.history.map(h => h.spVal), dashed: true },
    { name: 'Cumulative Contributed', color: COLORS.PRINC, data: res.history.map(h => h.contributed) }
  ];
  renderLegend('legP5Dca', 'chartP5Dca', dcaSer);
  setupChart('chartP5Dca', {
    type: 'line',
    labels: res.history.map(h => h.date),
    series: dcaSer,
    forceZero: true,
    formatY: v => fmtCur(v, dcaCur, 0)
  });
}

// ==================== INITIALIZATION ====================
window.addEventListener('resize', () => {
  Object.keys(CHART_REG).forEach(drawChartInstance);
});

renderAll();
</script>
</body>
</html>
HTML

out_path = File.expand_path("../Payment_Rails_Dashboard.html", __dir__)
File.write(out_path, html)
puts "Generated #{out_path} (#{File.size(out_path)} bytes)"
