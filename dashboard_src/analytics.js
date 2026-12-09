// Analytical Engine for Global Payment Rails Dashboard (2016-2026)
// Aligned with Manuscript_Final_V4_8:
// - Standard arithmetic excess-return Sharpe & Sortino (MAR = Rf)
// - Currency-specific period-mean benchmarks: FRED DTB3 (2.43% USD) & BSP 91D T-Bill (3.89% PHP)
// - Skewness, excess kurtosis, Jarque-Bera normality diagnostics
// - Correlated tests: Paired t, Wilcoxon, Moving-Block Bootstrap (L=20, seed=42),
//   Pitman-Morgan correlated variance test, Jobson-Korkie (Memmel) Sharpe test, Welch regime test

const MS_PER_DAY = 86400000;

function daysBetween(d1, d2) {
  return (new Date(d2 + 'T00:00:00Z') - new Date(d1 + 'T00:00:00Z')) / MS_PER_DAY;
}

function mean(arr) {
  let s = 0;
  for (let i = 0; i < arr.length; i++) s += arr[i];
  return s / arr.length;
}

function median(arr) {
  const s = arr.slice().sort((a, b) => a - b);
  const m = Math.floor(s.length / 2);
  return s.length % 2 ? s[m] : (s[m - 1] + s[m]) / 2;
}

function sdSample(arr) {
  const m = mean(arr);
  let ss = 0;
  for (let i = 0; i < arr.length; i++) {
    const d = arr[i] - m;
    ss += d * d;
  }
  return Math.sqrt(ss / (arr.length - 1));
}

function pearson(a, b) {
  const ma = mean(a), mb = mean(b);
  let num = 0, da = 0, db = 0;
  for (let i = 0; i < a.length; i++) {
    const xa = a[i] - ma, xb = b[i] - mb;
    num += xa * xb;
    da += xa * xa;
    db += xb * xb;
  }
  return num / Math.sqrt(da * db);
}

function maxDrawdownSeries(values) {
  let peak = values[0];
  let mdd = 0;
  const dd = new Array(values.length);
  for (let i = 0; i < values.length; i++) {
    if (values[i] > peak) peak = values[i];
    const cur = values[i] / peak - 1;
    dd[i] = cur;
    if (cur < mdd) mdd = cur;
  }
  return { mdd, series: dd };
}

function distDiagnostics(rets) {
  const n = rets.length;
  const m = mean(rets);
  let m2 = 0, m3 = 0, m4 = 0;
  for (let i = 0; i < n; i++) {
    const d = rets[i] - m;
    const d2 = d * d;
    m2 += d2;
    m3 += d2 * d;
    m4 += d2 * d2;
  }
  m2 /= n; m3 /= n; m4 /= n;
  const s = Math.sqrt(m2);
  const skew = m3 / (s * s * s);
  const exKurt = m4 / (m2 * m2) - 3;
  const jb = (n / 6) * (skew * skew + (exKurt * exKurt) / 4);
  return { skew, exKurt, jb, jbP: chi2Sf(jb, 2) };
}

function computeRiskMetrics(values, rets, years, rf) {
  const start = values[0];
  const end = values[values.length - 1];
  let minV = Infinity, maxV = -Infinity;
  for (let i = 0; i < values.length; i++) {
    if (values[i] < minV) minV = values[i];
    if (values[i] > maxV) maxV = values[i];
  }
  const cagr = Math.pow(end / start, 1 / years) - 1;
  const annMean = mean(rets) * 252;
  const annVol = sdSample(rets) * Math.sqrt(252);
  const isSeries = Array.isArray(rf);
  let annExcess, sharpeVol, downSq = 0;
  if (isSeries) {
    const exRets = new Array(rets.length);
    let sumEx = 0;
    for (let i = 0; i < rets.length; i++) {
      const diff = rets[i] - rf[i] / 252;
      exRets[i] = diff;
      sumEx += diff;
      if (diff < 0) downSq += diff * diff;
    }
    annExcess = (sumEx / rets.length) * 252;
    sharpeVol = sdSample(exRets) * Math.sqrt(252);
  } else {
    annExcess = annMean - rf;
    const rfDaily = rf / 252;
    for (let i = 0; i < rets.length; i++) {
      const diff = rets[i] - rfDaily;
      if (diff < 0) downSq += diff * diff;
    }
    sharpeVol = annVol;
  }
  const downVol = Math.sqrt(downSq / rets.length) * Math.sqrt(252);
  const sharpe = annExcess / sharpeVol;
  const sortino = annExcess / downVol;
  const { mdd, series: ddSeries } = maxDrawdownSeries(values);
  const dist = distDiagnostics(rets);
  return {
    start, end, min: minV, max: maxV,
    cagr, annMean, annExcess, annVol, downVol, sharpe, sortino, mdd,
    multiplier: end / start,
    ddSeries,
    skew: dist.skew, exKurt: dist.exKurt, jb: dist.jb, jbP: dist.jbP
  };
}

function computeRollingVol(rets, windowSize) {
  const out = new Array(rets.length).fill(null);
  for (let i = windowSize - 1; i < rets.length; i++) {
    let s = 0;
    for (let j = i - windowSize + 1; j <= i; j++) s += rets[j];
    const m = s / windowSize;
    let ss = 0;
    for (let j = i - windowSize + 1; j <= i; j++) {
      const d = rets[j] - m;
      ss += d * d;
    }
    out[i] = Math.sqrt(ss / (windowSize - 1)) * Math.sqrt(252) * 100;
  }
  return out;
}

// Deterministic seeded PRNG (seed = 42 per Manuscript V4_5)
function mulberry32(seed) {
  let a = seed >>> 0;
  return function() {
    a |= 0; a = (a + 0x6D2B79F5) | 0;
    let t = Math.imul(a ^ (a >>> 15), 1 | a);
    t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t;
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
  };
}

// Moving-Block Bootstrap (L = 20 trading days, seed = 42) for paired mean spreads & volatility diffs
function movingBlockBootstrap(a, b, B = 1500, L = 20, seed = 42) {
  const n = a.length;
  const diffs = new Array(n);
  for (let i = 0; i < n; i++) diffs[i] = a[i] - b[i];
  const obsMeanAnn = mean(diffs) * 252 * 100;
  const obsVolDiff = (sdSample(a) - sdSample(b)) * Math.sqrt(252) * 100;

  const rng = mulberry32(seed);
  const maxStart = n - L;
  const nBlocks = Math.ceil(n / L);
  const bootMeans = new Array(B);
  const bootVolDiffs = new Array(B);

  for (let bi = 0; bi < B; bi++) {
    let sumD = 0, sumA = 0, sumA2 = 0, sumB = 0, sumB2 = 0, cnt = 0;
    for (let blk = 0; blk < nBlocks; blk++) {
      const start = Math.floor(rng() * (maxStart + 1));
      const take = Math.min(L, n - cnt);
      for (let k = 0; k < take; k++) {
        const idx = start + k;
        const va = a[idx], vb = b[idx];
        sumD += va - vb;
        sumA += va; sumA2 += va * va;
        sumB += vb; sumB2 += vb * vb;
        cnt++;
      }
    }
    bootMeans[bi] = (sumD / n) * 252 * 100;
    const varA = (sumA2 - (sumA * sumA) / n) / (n - 1);
    const varB = (sumB2 - (sumB * sumB) / n) / (n - 1);
    bootVolDiffs[bi] = (Math.sqrt(Math.max(0, varA)) - Math.sqrt(Math.max(0, varB))) * Math.sqrt(252) * 100;
  }
  bootMeans.sort((x, y) => x - y);
  bootVolDiffs.sort((x, y) => x - y);
  return {
    obsMeanAnn,
    meanCiLow: bootMeans[Math.floor(0.025 * B)],
    meanCiHigh: bootMeans[Math.floor(0.975 * B)],
    obsVolDiff,
    volCiLow: bootVolDiffs[Math.floor(0.025 * B)],
    volCiHigh: bootVolDiffs[Math.floor(0.975 * B)]
  };
}

// Statistical distribution helpers
function logGamma(z) {
  const g = 7;
  const p = [
    0.99999999999980993, 676.5203681218851, -1259.1392167224028,
    771.32342877765313, -176.61502916214059, 12.507343278686905,
    -0.13857109526572012, 9.9843695780195716e-6, 1.5056327351493116e-7
  ];
  if (z < 0.5) return Math.log(Math.PI / Math.sin(Math.PI * z)) - logGamma(1 - z);
  z -= 1;
  let x = p[0];
  for (let i = 1; i < p.length; i++) x += p[i] / (z + i);
  const t = z + g + 0.5;
  return 0.5 * Math.log(2 * Math.PI) + (z + 0.5) * Math.log(t) - t + Math.log(x);
}

function betacf(a, b, x) {
  const maxit = 200, eps = 3e-14, fpmin = 1e-30;
  const qab = a + b, qap = a + 1, qam = a - 1;
  let c = 1, d = 1 - qab * x / qap;
  if (Math.abs(d) < fpmin) d = fpmin;
  d = 1 / d;
  let h = d;
  for (let m = 1; m <= maxit; m++) {
    const m2 = 2 * m;
    let aa = m * (b - m) * x / ((qam + m2) * (a + m2));
    d = 1 + aa * d; if (Math.abs(d) < fpmin) d = fpmin;
    c = 1 + aa / c; if (Math.abs(c) < fpmin) c = fpmin;
    d = 1 / d; h *= d * c;
    aa = -(a + m) * (qab + m) * x / ((a + m2) * (qap + m2));
    d = 1 + aa * d; if (Math.abs(d) < fpmin) d = fpmin;
    c = 1 + aa / c; if (Math.abs(c) < fpmin) c = fpmin;
    d = 1 / d;
    const del = d * c;
    h *= del;
    if (Math.abs(del - 1) < eps) break;
  }
  return h;
}

function betainc(a, b, x) {
  if (x <= 0) return 0;
  if (x >= 1) return 1;
  const bt = Math.exp(logGamma(a + b) - logGamma(a) - logGamma(b) + a * Math.log(x) + b * Math.log(1 - x));
  if (x < (a + 1) / (a + b + 2)) return bt * betacf(a, b, x) / a;
  return 1 - bt * betacf(b, a, 1 - x) / b;
}

function fPvalue(f, df1, df2) {
  if (f <= 0) return 1;
  return betainc(df2 / 2, df1 / 2, df2 / (df2 + df1 * f));
}

function tPvalueTwoTailed(t, df) {
  return betainc(df / 2, 0.5, df / (df + t * t));
}

function erfc(x) {
  const z = Math.abs(x);
  const t = 1 / (1 + 0.5 * z);
  const ans = t * Math.exp(-z * z - 1.26551223 + t * (1.00002368 + t * (0.37409196 +
    t * (0.09678418 + t * (-0.18628806 + t * (0.27886807 + t * (-1.13520398 +
    t * (1.48851587 + t * (-0.82215223 + t * 0.17087277)))))))));
  return x >= 0 ? ans : 2 - ans;
}

function chi2Sf(x, k) {
  const a = k / 2, xx = x / 2;
  if (xx <= 0) return 1;
  if (xx < a + 1) {
    let sum = 1 / a, del = sum, ap = a;
    for (let i = 0; i < 1000; i++) {
      ap += 1; del *= xx / ap; sum += del;
      if (Math.abs(del) < Math.abs(sum) * 1e-14) break;
    }
    return 1 - sum * Math.exp(-xx + a * Math.log(xx) - logGamma(a));
  } else {
    let b = xx + 1 - a, c = 1e30, d = 1 / b, h = d;
    for (let i = 1; i <= 1000; i++) {
      const an = -i * (i - a);
      b += 2;
      d = an * d + b; if (Math.abs(d) < 1e-30) d = 1e-30;
      c = b + an / c; if (Math.abs(c) < 1e-30) c = 1e-30;
      d = 1 / d;
      const del = d * c;
      h *= del;
      if (Math.abs(del - 1) < 1e-14) break;
    }
    return Math.exp(-xx + a * Math.log(xx) - logGamma(a)) * h;
  }
}

function oneWayAnova(groups) {
  const k = groups.length;
  let nTot = 0, grandSum = 0;
  const gMeans = groups.map(g => { nTot += g.length; const m = mean(g); grandSum += m * g.length; return m; });
  const grandMean = grandSum / nTot;
  let ssB = 0, ssW = 0;
  for (let i = 0; i < k; i++) {
    ssB += groups[i].length * Math.pow(gMeans[i] - grandMean, 2);
    for (let j = 0; j < groups[i].length; j++) {
      ssW += Math.pow(groups[i][j] - gMeans[i], 2);
    }
  }
  const df1 = k - 1, df2 = nTot - k;
  const f = (ssB / df1) / (ssW / df2);
  return { f, p: fPvalue(f, df1, df2), df1, df2 };
}

function kruskalWallis(groups) {
  const all = [];
  for (let gi = 0; gi < groups.length; gi++) {
    for (let j = 0; j < groups[gi].length; j++) all.push([groups[gi][j], gi]);
  }
  all.sort((a, b) => a[0] - b[0]);
  const n = all.length;
  const rankSums = new Array(groups.length).fill(0);
  let i = 0, tieCorr = 0;
  while (i < n) {
    let j = i;
    while (j < n && all[j][0] === all[i][0]) j++;
    const t = j - i;
    const avgRank = (i + 1 + j) / 2;
    for (let idx = i; idx < j; idx++) rankSums[all[idx][1]] += avgRank;
    if (t > 1) tieCorr += t * t * t - t;
    i = j;
  }
  let sumR = 0;
  for (let gi = 0; gi < groups.length; gi++) sumR += (rankSums[gi] * rankSums[gi]) / groups[gi].length;
  let h = (12 / (n * (n + 1))) * sumR - 3 * (n + 1);
  const denom = 1 - tieCorr / (n * n * n - n);
  if (denom > 0) h /= denom;
  return { h, p: chi2Sf(h, groups.length - 1) };
}

function leveneMedian(groups) {
  const z = groups.map(g => {
    const med = median(g);
    return g.map(x => Math.abs(x - med));
  });
  return oneWayAnova(z);
}

function pairedTTest(a, b) {
  const diffs = a.map((x, i) => x - b[i]);
  const n = diffs.length;
  const m = mean(diffs);
  const s = sdSample(diffs);
  const t = m / (s / Math.sqrt(n));
  return { t, p: tPvalueTwoTailed(t, n - 1), meanDiff: m, sdDiff: s, df: n - 1 };
}

function friedmanTest(groups) {
  const k = groups.length;
  const n = groups[0].length;
  const rankSums = new Array(k).fill(0);
  let tieSum = 0;
  for (let i = 0; i < n; i++) {
    const row = groups.map((g, j) => [g[i], j]).sort((a, b) => a[0] - b[0]);
    let idx = 0;
    while (idx < k) {
      let j = idx;
      while (j < k && row[j][0] === row[idx][0]) j++;
      const t = j - idx;
      if (t > 1) tieSum += t * t * t - t;
      const avgR = (idx + 1 + j) / 2;
      for (let m = idx; m < j; m++) rankSums[row[m][1]] += avgR;
      idx = j;
    }
  }
  let ssR = 0;
  for (let j = 0; j < k; j++) ssR += rankSums[j] * rankSums[j];
  let chi2 = (12 / (n * k * (k + 1))) * ssR - 3 * n * (k + 1);
  const tieDenom = 1 - tieSum / (n * k * (k * k - 1));
  if (tieDenom > 0) chi2 /= tieDenom;
  const p = chi2Sf(chi2, k - 1);
  return { chi2, p, df: k - 1 };
}

function welchTTest(a, b) {
  const na = a.length, nb = b.length;
  const ma = mean(a), mb = mean(b);
  const va = Math.pow(sdSample(a), 2), vb = Math.pow(sdSample(b), 2);
  const se = Math.sqrt(va / na + vb / nb);
  const t = (ma - mb) / se;
  const df = Math.pow(va / na + vb / nb, 2) / (Math.pow(va / na, 2) / (na - 1) + Math.pow(vb / nb, 2) / (nb - 1));
  return { t, p: tPvalueTwoTailed(t, df), df, ma, mb };
}

// Pitman-Morgan correlated-sample variance test (df = n - 2)
function pitmanMorganTest(a, b) {
  const n = a.length;
  const s1 = sdSample(a), s2 = sdSample(b);
  const r = pearson(a, b);
  const t = ((s1 * s1 - s2 * s2) * Math.sqrt(n - 2)) / (2 * s1 * s2 * Math.sqrt(1 - r * r));
  return { t, df: n - 2, p: tPvalueTwoTailed(t, n - 2), volDiffAnn: (s1 - s2) * Math.sqrt(252) * 100 };
}

// Jobson-Korkie (Memmel 2003 corrected) Sharpe-ratio difference test
function jobsonKorkieSharpeTest(retsA, retsB, rf) {
  const n = retsA.length;
  const rfD = rf / 252;
  const exA = retsA.map(r => r - rfD);
  const exB = retsB.map(r => r - rfD);
  const srA_d = mean(exA) / sdSample(exA);
  const srB_d = mean(exB) / sdSample(exB);
  const rho = pearson(exA, exB);
  const theta = (1 / n) * (2 * (1 - rho) + 0.5 * (srA_d * srA_d + srB_d * srB_d - 2 * srA_d * srB_d * rho * rho));
  const z = (srA_d - srB_d) / Math.sqrt(theta);
  const p = erfc(Math.abs(z) / Math.sqrt(2));
  const dSrAnn = (srA_d - srB_d) * Math.sqrt(252);
  const seAnn = Math.sqrt(theta * 252);
  return { z, p, dSr: dSrAnn, ciLow: dSrAnn - 1.96 * seAnn, ciHigh: dSrAnn + 1.96 * seAnn };
}

function exactWilcoxonTwoTailedP(n, wInt) {
  const maxSum = n * (n + 1) / 2;
  const target = Math.min(wInt, maxSum - wInt);
  const dp = new Array(target + 1).fill(0);
  dp[0] = 1;
  for (let r = 1; r <= n; r++) {
    for (let s = target; s >= r; s--) {
      dp[s] += dp[s - r];
    }
  }
  let tail = 0;
  for (let s = 0; s <= target; s++) tail += dp[s];
  return Math.min(1, (2 * tail) / Math.pow(2, n));
}

function wilcoxonSignedRank(a, b) {
  const diffs = [];
  for (let i = 0; i < a.length; i++) {
    const d = a[i] - b[i];
    if (d !== 0) diffs.push([Math.abs(d), d > 0 ? 1 : -1]);
  }
  diffs.sort((x, y) => x[0] - y[0]);
  const n = diffs.length;
  let wPlus = 0, wMinus = 0, i = 0, hasTies = false, tieSum = 0;
  while (i < n) {
    let j = i;
    while (j < n && diffs[j][0] === diffs[i][0]) j++;
    const t = j - i;
    if (t > 1) {
      hasTies = true;
      tieSum += t * t * t - t;
    }
    const avgR = (i + 1 + j) / 2;
    for (let idx = i; idx < j; idx++) {
      if (diffs[idx][1] > 0) wPlus += avgR; else wMinus += avgR;
    }
    i = j;
  }
  const w = Math.min(wPlus, wMinus);
  const mu = n * (n + 1) / 4;
  const sigma = Math.sqrt(Math.max(1e-12, (n * (n + 1) * (2 * n + 1)) / 24 - tieSum / 48));
  const z = Math.abs(w - mu) / sigma;
  const pApprox = erfc(z / Math.sqrt(2));
  const p = (!hasTies && n > 0 && n <= 50) ? exactWilcoxonTwoTailedP(n, Math.round(w)) : pApprox;
  return { w, p, pApprox, wPlus, wMinus };
}

function simulatePortfolio(daily, weights, rebalMode, rfUsd, rfPhp, startIdx = 0, endIdx = daily.length - 1) {
  const wV = weights.v, wMA = weights.ma, wAXP = weights.axp;
  const len = endIdx - startIdx + 1;
  const portUsd = new Array(len);
  const portPhp = new Array(len);
  const portRetsUsd = new Array(len - 1);
  const portRetsPhp = new Array(len - 1);

  portUsd[0] = 100.0;
  portPhp[0] = 100.0;

  let shV = (100 * wV) / daily[startIdx][1];
  let shMA = (100 * wMA) / daily[startIdx][2];
  let shAXP = (100 * wAXP) / daily[startIdx][3];

  for (let k = 1; k < len; k++) {
    const i = startIdx + k;
    const prev = daily[i - 1], cur = daily[i];
    const rv = cur[1] / prev[1] - 1;
    const rma = cur[2] / prev[2] - 1;
    const raxp = cur[3] / prev[3] - 1;
    const rfx = cur[5] / prev[5] - 1;

    let rp;
    if (rebalMode === 'daily') {
      rp = wV * rv + wMA * rma + wAXP * raxp;
      portUsd[k] = portUsd[k - 1] * (1 + rp);
    } else {
      const val = shV * cur[1] + shMA * cur[2] + shAXP * cur[3];
      rp = val / portUsd[k - 1] - 1;
      portUsd[k] = val;
      const curMonth = cur[0].slice(0, 7), prevMonth = prev[0].slice(0, 7);
      const curQ = Math.floor((parseInt(cur[0].slice(5, 7), 10) - 1) / 3);
      const prevQ = Math.floor((parseInt(prev[0].slice(5, 7), 10) - 1) / 3);
      const shouldRebal = (rebalMode === 'monthly' && curMonth !== prevMonth) ||
                          (rebalMode === 'quarterly' && (curQ !== prevQ || cur[0].slice(0, 4) !== prev[0].slice(0, 4)));
      if (shouldRebal) {
        shV = (val * wV) / cur[1];
        shMA = (val * wMA) / cur[2];
        shAXP = (val * wAXP) / cur[3];
      }
    }
    const rpPhp = (1 + rp) * (1 + rfx) - 1;
    portRetsUsd[k - 1] = rp;
    portRetsPhp[k - 1] = rpPhp;
    portPhp[k] = portPhp[k - 1] * (1 + rpPhp);
  }

  const years = daysBetween(daily[startIdx][0], daily[endIdx][0]) / 365.25;
  const sliceRf = rf => (Array.isArray(rf) && rf.length === daily.length) ? rf.slice(startIdx + 1, endIdx + 1) : rf;
  return {
    portUsd, portPhp, portRetsUsd, portRetsPhp, years,
    usdMetrics: computeRiskMetrics(portUsd, portRetsUsd, years, sliceRf(rfUsd)),
    phpMetrics: computeRiskMetrics(portPhp, portRetsPhp, years, sliceRf(rfPhp))
  };
}

function computeQuarterlyBenchmarkTest(daily, portUsd, sp500Quarterly) {
  const qPortWealth = [];
  const qDates = [];
  const qSpClose = [];
  for (let qi = 0; qi < sp500Quarterly.length; qi++) {
    const qDate = sp500Quarterly[qi].date;
    let idx = -1;
    for (let di = daily.length - 1; di >= 0; di--) {
      if (daily[di][0] <= qDate) { idx = di; break; }
    }
    qDates.push(qDate);
    qPortWealth.push(portUsd[idx]);
    qSpClose.push(sp500Quarterly[qi].close);
  }
  const portQ = [], spQ = [], spreads = [], labels = [];
  for (let i = 1; i < qPortWealth.length; i++) {
    const pq = (qPortWealth[i] / qPortWealth[i - 1] - 1) * 100;
    const sq = (qSpClose[i] / qSpClose[i - 1] - 1) * 100;
    portQ.push(pq);
    spQ.push(sq);
    spreads.push(pq - sq);
    labels.push(qDates[i]);
  }
  const tRes = pairedTTest(portQ, spQ);
  const wRes = wilcoxonSignedRank(portQ, spQ);
  return {
    labels, portQ, spQ, spreads,
    meanPortQ: mean(portQ),
    meanSpQ: mean(spQ),
    tRes, wRes
  };
}

function runDCASimulation(daily, weights, currency, initialAmt, monthlyAmt, rebalFreq = 'monthly') {
  const wV = weights.v, wMA = weights.ma, wAXP = weights.axp;
  let shV = 0, shMA = 0, shAXP = 0, shSP = 0;
  let contributed = 0;
  let prevMonth = '';
  let deposits = 0;
  const history = [];

  for (let i = 0; i < daily.length; i++) {
    const [date, vUsd, maUsd, axpUsd, spUsd, fx] = daily[i];
    const mult = currency === 'PHP' ? fx : 1.0;
    const pV = vUsd * mult, pMA = maUsd * mult, pAXP = axpUsd * mult, pSP = spUsd * mult;
    const month = date.slice(0, 7);

    let invest = 0;
    if (i === 0) { invest = initialAmt + monthlyAmt; deposits++; }
    else if (month !== prevMonth) { invest = monthlyAmt; deposits++; }
    prevMonth = month;

    if (invest > 0) {
      contributed += invest;
      const curPortVal = shV * pV + shMA * pMA + shAXP * pAXP + invest;
      shV = (curPortVal * wV) / pV;
      shMA = (curPortVal * wMA) / pMA;
      shAXP = (curPortVal * wAXP) / pAXP;
      shSP += invest / pSP;
    } else if (rebalFreq === 'daily') {
      const curPortVal = shV * pV + shMA * pMA + shAXP * pAXP;
      shV = (curPortVal * wV) / pV;
      shMA = (curPortVal * wMA) / pMA;
      shAXP = (curPortVal * wAXP) / pAXP;
    }

    const portVal = shV * pV + shMA * pMA + shAXP * pAXP;
    const spVal = shSP * pSP;
    if (i === 0 || i === daily.length - 1 || (i + 1 < daily.length && daily[i + 1][0].slice(0, 7) !== month)) {
      history.push({ date, contributed, portVal, spVal });
    }
  }

  const last = history[history.length - 1];
  return {
    deposits,
    checkpoints: history.length,
    contributed: last.contributed,
    portFinal: last.portVal,
    spFinal: last.spVal,
    portGain: last.portVal - last.contributed,
    spGain: last.spVal - last.contributed,
    portRoi: (last.portVal / last.contributed - 1) * 100,
    spRoi: (last.spVal / last.contributed - 1) * 100,
    history
  };
}
