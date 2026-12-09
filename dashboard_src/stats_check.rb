require "rexml/document"
require "date"
require "json"

def excel_date(serial)
  (Date.new(1899, 12, 30) + serial.to_i).strftime("%Y-%m-%d")
end

def read_sheet(file, sheet_xml)
  ss = []
  ss_raw = `unzip -p "#{file}" xl/sharedStrings.xml 2>/dev/null`
  unless ss_raw.empty?
    ss_doc = REXML::Document.new(ss_raw)
    ss_doc.elements.each("//si") { |si| ss << si.elements.to_a(".//t").map(&:text).join }
  end
  doc = REXML::Document.new(`unzip -p "#{file}" #{sheet_xml}`)
  doc.elements.to_a("//row").map do |r|
    rv = {}
    r.elements.each("c") do |c|
      col = c.attributes["r"].gsub(/[0-9]/, "")
      t = c.attributes["t"]
      v = c.elements["v"]&.text
      is_t = c.elements["is"]&.elements&.to_a(".//t")&.map(&:text)&.join
      rv[col] = (t == "s" && v) ? ss[v.to_i] : (t == "inlineStr" ? is_t : v)
    end
    [r.attributes["r"].to_i, rv]
  end
end

# Stats helpers
def mean(a); a.sum / a.size.to_f; end
def median(a)
  s = a.sort
  m = s.size / 2
  s.size.odd? ? s[m] : (s[m-1] + s[m]) / 2.0
end
def sd(a)
  m = mean(a)
  Math.sqrt(a.sum { |x| (x - m)**2 } / (a.size - 1).to_f)
end

# Incomplete beta / regularized incomplete beta for F and t p-values
def log_gamma(z)
  # Lanczos approximation
  g = 7
  p = [
    0.99999999999980993, 676.5203681218851, -1259.1392167224028,
    771.32342877765313, -176.61502916214059, 12.507343278686905,
    -0.13857109526572012, 9.9843695780195716e-6, 1.5056327351493116e-7
  ]
  if z < 0.5
    Math.log(Math::PI / Math.sin(Math::PI * z)) - log_gamma(1.0 - z)
  else
    z -= 1.0
    x = p[0]
    (1...p.size).each { |i| x += p[i] / (z + i) }
    t = z + g + 0.5
    0.5 * Math.log(2.0 * Math::PI) + (z + 0.5) * Math.log(t) - t + Math.log(x)
  end
end

def betacf(a, b, x)
  maxit = 200
  eps = 3e-14
  fpmin = 1e-30
  qab = a + b; qap = a + 1.0; qam = a - 1.0
  c = 1.0; d = 1.0 - qab * x / qap
  d = fpmin if d.abs < fpmin
  d = 1.0 / d; h = d
  (1..maxit).each do |m|
    m2 = 2 * m
    aa = m * (b - m) * x / ((qam + m2) * (a + m2))
    d = 1.0 + aa * d; d = fpmin if d.abs < fpmin
    c = 1.0 + aa / c; c = fpmin if c.abs < fpmin
    d = 1.0 / d; h *= d * c
    aa = -(a + m) * (qab + m) * x / ((a + m2) * (qap + m2))
    d = 1.0 + aa * d; d = fpmin if d.abs < fpmin
    c = 1.0 + aa / c; c = fpmin if c.abs < fpmin
    d = 1.0 / d; del = d * c; h *= del
    break if (del - 1.0).abs < eps
  end
  h
end

def betainc(a, b, x)
  return 0.0 if x <= 0.0
  return 1.0 if x >= 1.0
  bt = Math.exp(log_gamma(a + b) - log_gamma(a) - log_gamma(b) + a * Math.log(x) + b * Math.log(1.0 - x))
  if x < (a + 1.0) / (a + b + 2.0)
    bt * betacf(a, b, x) / a
  else
    1.0 - bt * betacf(b, a, 1.0 - x) / b
  end
end

def f_pvalue(f, df1, df2)
  x = df2.to_f / (df2.to_f + df1.to_f * f)
  betainc(df2 / 2.0, df1 / 2.0, x)
end

def t_pvalue_two_tailed(t, df)
  x = df.to_f / (df.to_f + t * t)
  betainc(df / 2.0, 0.5, x)
end

def chi2_sf(x, k)
  # Regularized upper gamma Q(k/2, x/2) via series/continued fraction
  a = k / 2.0
  xx = x / 2.0
  return 1.0 if xx <= 0
  if xx < a + 1.0
    sum = 1.0 / a; del = sum; ap = a
    1000.times do
      ap += 1.0; del *= xx / ap; sum += del
      break if del.abs < sum.abs * 1e-14
    end
    1.0 - sum * Math.exp(-xx + a * Math.log(xx) - log_gamma(a))
  else
    b = xx + 1.0 - a; c = 1e30; d = 1.0 / b; h = d
    (1..1000).each do |i|
      an = -i * (i - a); b += 2.0
      d = an * d + b; d = 1e-30 if d.abs < 1e-30
      c = b + an / c; c = 1e-30 if c.abs < 1e-30
      d = 1.0 / d; del = d * c; h *= del
      break if (del - 1.0).abs < 1e-14
    end
    Math.exp(-xx + a * Math.log(xx) - log_gamma(a)) * h
  end
end

def one_way_anova(groups)
  k = groups.size
  n_tot = groups.sum(&:size)
  grand_mean = mean(groups.flatten)
  ss_between = groups.sum { |g| g.size * (mean(g) - grand_mean)**2 }
  ss_within = groups.sum { |g| gm = mean(g); g.sum { |x| (x - gm)**2 } }
  df1 = k - 1
  df2 = n_tot - k
  f = (ss_between / df1) / (ss_within / df2)
  p = f_pvalue(f, df1, df2)
  [f, p, df1, df2]
end

def kruskal_wallis(groups)
  all = []
  groups.each_with_index { |g, gi| g.each { |v| all << [v, gi] } }
  all.sort_by!(&:first)
  n = all.size
  ranks = Array.new(groups.size) { [] }
  i = 0
  tie_corr = 0.0
  while i < n
    j = i
    j += 1 while j < n && all[j][0] == all[i][0]
    t = j - i
    avg_rank = (i + 1 + j) / 2.0
    (i...j).each { |idx| ranks[all[idx][1]] << avg_rank }
    tie_corr += (t**3 - t) if t > 1
    i = j
  end
  h = (12.0 / (n * (n + 1))) * ranks.sum { |r| (r.sum**2) / r.size.to_f } - 3.0 * (n + 1)
  denom = 1.0 - tie_corr / (n**3 - n).to_f
  h /= denom if denom > 0
  p = chi2_sf(h, groups.size - 1)
  [h, p]
end

def levene_median(groups)
  z_groups = groups.map do |g|
    med = median(g)
    g.map { |x| (x - med).abs }
  end
  one_way_anova(z_groups)
end

def levene_mean(groups)
  z_groups = groups.map do |g|
    m = mean(g)
    g.map { |x| (x - m).abs }
  end
  one_way_anova(z_groups)
end

def paired_t_test(a, b)
  diffs = a.zip(b).map { |x, y| x - y }
  n = diffs.size
  m = mean(diffs)
  s = sd(diffs)
  t = m / (s / Math.sqrt(n))
  p = t_pvalue_two_tailed(t, n - 1)
  [t, p, m, s, n - 1]
end

def wilcoxon_signed_rank(a, b)
  diffs = a.zip(b).map { |x, y| x - y }.reject(&:zero?)
  n = diffs.size
  abs_sorted = diffs.map { |d| [d.abs, d > 0 ? 1 : -1] }.sort_by(&:first)
  w_plus = 0.0
  w_minus = 0.0
  i = 0
  while i < n
    j = i
    j += 1 while j < n && abs_sorted[j][0] == abs_sorted[i][0]
    avg_r = (i + 1 + j) / 2.0
    (i...j).each do |idx|
      if abs_sorted[idx][1] > 0; w_plus += avg_r; else w_minus += avg_r; end
    end
    i = j
  end
  w = [w_plus, w_minus].min
  # Normal approximation for n=39
  mu = n * (n + 1) / 4.0
  sigma = Math.sqrt(n * (n + 1) * (2 * n + 1) / 24.0)
  z = (w - mu).abs / sigma
  # two-tailed normal p via erfc
  p = Math.erfc(z / Math.sqrt(2.0))
  [w, p, w_plus, w_minus]
end

# Load data
fin_file = "Visa_Mastercard_Amex_40Q_Financials_v2.xlsx"
yf_file = "YahooFinance_Daily_FX_and_Stocks_Oct2016_Sep2026_v2.xlsx"

fin_rows = read_sheet(fin_file, "xl/worksheets/sheet1.xml")
quarters = fin_rows.select { |rn, _| rn >= 6 && rn <= 45 }.map do |_, r|
  {
    date: r["A"],
    v_rev: r["B"].to_f, v_ni: r["C"].to_f, v_eps: r["D"].to_f,
    ma_rev: r["E"].to_f, ma_ni: r["F"].to_f, ma_eps: r["G"].to_f,
    axp_rev: r["H"].to_f,
    axp_ni: (r["I"] && !r["I"].empty?) ? r["I"].to_f : nil,
    axp_eps: r["J"].to_f
  }
end.sort_by { |q| q[:date] }

axp_valid_ni = quarters.select { |q| q[:axp_ni] }
axp_margins_valid = axp_valid_ni.map { |q| q[:axp_ni] / q[:axp_rev] * 100.0 }
puts "AXP Net Margin (13 non-null Qs, Q3 2023-Q3 2026): mean=#{mean(axp_margins_valid).round(2)}%"

v_qoq = (1...40).map { |i| (quarters[i][:v_rev] / quarters[i-1][:v_rev] - 1.0) * 100.0 }
ma_qoq = (1...40).map { |i| (quarters[i][:ma_rev] / quarters[i-1][:ma_rev] - 1.0) * 100.0 }
axp_qoq = (1...40).map { |i| (quarters[i][:axp_rev] / quarters[i-1][:axp_rev] - 1.0) * 100.0 }

v_yoy = (4...40).map { |i| (quarters[i][:v_rev] / quarters[i-4][:v_rev] - 1.0) * 100.0 }
ma_yoy = (4...40).map { |i| (quarters[i][:ma_rev] / quarters[i-4][:ma_rev] - 1.0) * 100.0 }
axp_yoy = (4...40).map { |i| (quarters[i][:axp_rev] / quarters[i-4][:axp_rev] - 1.0) * 100.0 }

puts "\n--- H01 (QoQ & YoY Revenue Growth) ---"
puts "QoQ ANOVA: #{one_way_anova([v_qoq, ma_qoq, axp_qoq]).map { |x| x.round(4) }.inspect}"
puts "QoQ KW: #{kruskal_wallis([v_qoq, ma_qoq, axp_qoq]).map { |x| x.round(4) }.inspect}"
puts "YoY ANOVA: #{one_way_anova([v_yoy, ma_yoy, axp_yoy]).map { |x| x.round(4) }.inspect}"
puts "YoY KW: #{kruskal_wallis([v_yoy, ma_yoy, axp_yoy]).map { |x| x.round(4) }.inspect}"

# Daily returns
merged_rows = read_sheet(yf_file, "xl/worksheets/sheet1.xml")[1..-1]
aligned = merged_rows.reject { |_, r| r["E"].nil? || r["E"].empty? }.map do |_, r|
  {
    date: excel_date(r["A"]),
    axp_usd: r["B"].to_f, ma_usd: r["C"].to_f, fx: r["D"].to_f, v_usd: r["E"].to_f,
    sp_usd: r["I"].to_f
  }
end

rv = []; rma = []; raxp = []; rsp = []; rport = []; dates_ret = []
(1...aligned.size).each do |i|
  v = aligned[i][:v_usd] / aligned[i-1][:v_usd] - 1.0
  m = aligned[i][:ma_usd] / aligned[i-1][:ma_usd] - 1.0
  a = aligned[i][:axp_usd] / aligned[i-1][:axp_usd] - 1.0
  s = aligned[i][:sp_usd] / aligned[i-1][:sp_usd] - 1.0
  rv << v; rma << m; raxp << a; rsp << s
  rport << 0.45 * v + 0.40 * m + 0.15 * a
  dates_ret << aligned[i][:date]
end

puts "\n--- H02 (Daily USD Returns, N=2511) ---"
puts "Daily ANOVA: #{one_way_anova([rv, rma, raxp]).map { |x| x.round(4) }.inspect}"
puts "Daily KW: #{kruskal_wallis([rv, rma, raxp]).map { |x| x.round(4) }.inspect}"
puts "Levene (median): #{levene_median([rv, rma, raxp]).map { |x| x.round(6) }.inspect}"
puts "Levene (mean): #{levene_mean([rv, rma, raxp]).map { |x| x.round(6) }.inspect}"
puts "Paired t V vs MA: #{paired_t_test(rv, rma).map { |x| x.round(4) }.inspect}"
puts "Paired t V vs AXP: #{paired_t_test(rv, raxp).map { |x| x.round(4) }.inspect}"
puts "Paired t MA vs AXP: #{paired_t_test(rma, raxp).map { |x| x.round(4) }.inspect}"

# Regime check: Pre-2020 vs 2020-2026
pre_idx = dates_ret.each_index.select { |i| dates_ret[i] < "2020-01-01" }
post_idx = dates_ret.each_index.select { |i| dates_ret[i] >= "2020-01-01" }
puts "\n--- Regime Split (Pre-2020: N=#{pre_idx.size}, 2020-2026: N=#{post_idx.size}) ---"
[["V", rv], ["MA", rma], ["AXP", raxp], ["Port", rport], ["SP500", rsp]].each do |nm, arr|
  p1 = pre_idx.map { |i| arr[i] }
  p2 = post_idx.map { |i| arr[i] }
  v1 = (sd(p1) * Math.sqrt(252) * 100).round(2)
  v2 = (sd(p2) * Math.sqrt(252) * 100).round(2)
  lev = levene_median([p1, p2])
  puts "#{nm}: Pre2020 AnnVol=#{v1}%, 2020-26 AnnVol=#{v2}%, Levene F=#{lev[0].round(2)} (p=#{lev[1].round(4)})"
end

# H03: 39 matched quarterly intervals (Q1 2017 - Q3 2026)
sp_q = read_sheet(yf_file, "xl/worksheets/sheet6.xml")[1..-1].map do |_, r|
  { date: excel_date(r["A"]), close: r["B"].to_f, qoq: r["C"] ? r["C"].to_f : nil }
end.sort_by { |x| x[:date] }

# Compound daily portfolio wealth to exact quarter-end dates (last trading day <= quarter_end)
port_w = [100.0]
rport.each { |r| port_w << port_w.last * (1.0 + r) }
q_port_w = sp_q.map do |q|
  idx = aligned.rindex { |d| d[:date] <= q[:date] }
  [q[:date], port_w[idx], q[:close], q[:qoq]]
end
port_q_rets = (1...q_port_w.size).map { |i| (q_port_w[i][1] / q_port_w[i-1][1] - 1.0) * 100.0 }
sp_q_rets = (1...q_port_w.size).map { |i| (q_port_w[i][2] / q_port_w[i-1][2] - 1.0) * 100.0 }

puts "\n--- H03 (39 Matched Quarters Q1 2017 - Q3 2026) ---"
puts "Port mean qtr: #{mean(port_q_rets).round(4)}%, SP500 mean qtr: #{mean(sp_q_rets).round(4)}%"
puts "Paired t-test: #{paired_t_test(port_q_rets, sp_q_rets).map { |x| x.round(4) }.inspect}"
puts "Wilcoxon: #{wilcoxon_signed_rank(port_q_rets, sp_q_rets).map { |x| x.round(4) }.inspect}"

# Out-of-sample split: Dev (Oct 3, 2016 - Dec 31, 2020) vs Holdout (Jan 1, 2021 - Sep 30, 2026)
dev_end = aligned.rindex { |d| d[:date] <= "2020-12-31" }
puts "\n--- Out-of-Sample Check ---"
puts "Dev end date: #{aligned[dev_end][:date]} (idx=#{dev_end}), Holdout start: #{aligned[dev_end+1][:date]}"
dev_yrs = (Date.parse(aligned[dev_end][:date]) - Date.parse(aligned[0][:date])).to_f / 365.25
hold_yrs = (Date.parse(aligned.last[:date]) - Date.parse(aligned[dev_end][:date])).to_f / 365.25
dev_cagr = ((port_w[dev_end] / port_w[0])**(1.0/dev_yrs) - 1.0)*100
hold_cagr = ((port_w.last / port_w[dev_end])**(1.0/hold_yrs) - 1.0)*100
sp_dev_cagr = ((aligned[dev_end][:sp_usd] / aligned[0][:sp_usd])**(1.0/dev_yrs) - 1.0)*100
sp_hold_cagr = ((aligned.last[:sp_usd] / aligned[dev_end][:sp_usd])**(1.0/hold_yrs) - 1.0)*100
puts "Dev (2016-2020): Port CAGR=#{dev_cagr.round(2)}% vs SP500=#{sp_dev_cagr.round(2)}%"
puts "Holdout (2021-2026): Port CAGR=#{hold_cagr.round(2)}% vs SP500=#{sp_hold_cagr.round(2)}%"
