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

yf_file = "YahooFinance_Daily_FX_and_Stocks_Oct2016_Sep2026_v2.xlsx"
fin_file = "Visa_Mastercard_Amex_40Q_Financials_v2.xlsx"

# 1. Daily aligned series (2,512 rows)
merged_rows = read_sheet(yf_file, "xl/worksheets/sheet1.xml")[1..-1]
daily = []
merged_rows.each do |_, r|
  next if r["E"].nil? || r["E"].empty?
  daily << [
    excel_date(r["A"]),
    r["E"].to_f.round(4), # V
    r["C"].to_f.round(4), # MA
    r["B"].to_f.round(4), # AXP
    r["I"].to_f.round(4), # GSPC
    r["D"].to_f.round(4)  # FX
  ]
end

# 2. Intraday ranges from individual ticker sheets
def ticker_range(file, sheet_xml)
  rows = read_sheet(file, sheet_xml)[1..-1]
  highs = rows.map { |_, r| r["D"].to_f }
  lows = rows.map { |_, r| r["E"].to_f }
  closes = rows.map { |_, r| r["C"].to_f }
  {
    count: rows.size,
    startClose: closes.first.round(2),
    endClose: closes.last.round(2),
    closeLow: closes.min.round(2),
    closeHigh: closes.max.round(2),
    intradayLow: lows.min.round(2),
    intradayHigh: highs.max.round(2)
  }
end

ranges = {
  V: ticker_range(yf_file, "xl/worksheets/sheet3.xml"),
  MA: ticker_range(yf_file, "xl/worksheets/sheet4.xml"),
  AXP: ticker_range(yf_file, "xl/worksheets/sheet5.xml"),
  GSPC: ticker_range(yf_file, "xl/worksheets/sheet7.xml"),
  FX: ticker_range(yf_file, "xl/worksheets/sheet2.xml")
}

# 3. Quarterly S&P 500 benchmark (40 quarters)
sp_q = read_sheet(yf_file, "xl/worksheets/sheet6.xml")[1..-1].map do |_, r|
  {
    date: excel_date(r["A"]),
    close: r["B"].to_f.round(2),
    qoq: r["C"] ? r["C"].to_f.round(4) : nil,
    yoy: r["D"] ? r["D"].to_f.round(4) : nil
  }
end.sort_by { |x| x[:date] }

# 4. 40Q Financial Data
fin_rows = read_sheet(fin_file, "xl/worksheets/sheet1.xml")
quarters = fin_rows.select { |rn, _| rn >= 6 && rn <= 45 }.map do |_, r|
  axp_ni_raw = r["I"]
  axp_ni = (axp_ni_raw && axp_ni_raw.match?(/\A-?\d+(\.\d+)?\z/)) ? axp_ni_raw.to_f.round(4) : nil
  {
    date: r["A"],
    vRev: r["B"].to_f.round(4),
    vNi: r["C"].to_f.round(4),
    vEps: r["D"].to_f.round(4),
    maRev: r["E"].to_f.round(4),
    maNi: r["F"].to_f.round(4),
    maEps: r["G"].to_f.round(4),
    axpRev: r["H"].to_f.round(4),
    axpNi: axp_ni,
    axpEps: r["J"].to_f.round(4)
  }
end.sort_by { |q| q[:date] }

payload = {
  daily: daily,
  ranges: ranges,
  sp500Quarterly: sp_q,
  financials40Q: quarters
}

out_json = File.join(__dir__, "dashboard_data.json")
File.write(out_json, JSON.generate(payload))
puts "Exported dashboard_data.json: #{daily.size} daily rows, #{quarters.size} quarters, #{sp_q.size} SP500 quarters"
puts "Size: #{File.size(out_json)} bytes"
