# Estimating Price Elasticity and Margin Impact from Historical Sales (Ước lượng độ co giãn giá và tác động biên lợi nhuận từ dữ liệu bán hàng)

> **Category / Danh mục:** Data Analytics & Spreadsheets | **Repository:** `vbc-official/dat-unit-price-elasticity-analysis` | **License:** MIT

- **EN:** Estimates product price elasticity of demand from historical transaction and pricing data using log-log regression with seasonality controls, and simulates revenue and gross margin tradeoffs.
- **VI:** **Ước lượng độ co giãn giá và tác động biên lợi nhuận từ dữ liệu bán hàng** - Ước lượng độ co giãn của cầu theo giá từ dữ liệu giao dịch lịch sử bằng hồi quy log-log có kiểm soát mùa vụ, đồng thời mô phỏng đánh đổi giữa doanh thu và biên lợi nhuận gộp.

---

## 1. Overview & Core Capabilities / Tổng quan & Chức năng

This bilingual SEO skill equips AI agents and practitioners with a complete, repeatable execution workflow for **Estimating Price Elasticity and Margin Impact from Historical Sales** (**Ước lượng độ co giãn giá và tác động biên lợi nhuận từ dữ liệu bán hàng**):
1. **Input Schema Enforcement / Kiểm tra đầu vào:** Validates 4 required input fields before execution begins.
2. **Structured 5-Step Workflow / Quy trình 5 bước chuẩn:** Guides execution from discovery and standards checks through final deliverable generation.
3. **Guardrails & Quality Gate / Kiểm soát chất lượng:** Enforces domain rules, highlights common failure modes, and provides a 4-item verification checklist.

## 2. When to Use & Sample Prompts / Khi nào sử dụng & Câu lệnh mẫu

- Evaluating whether a planned price increase or discount promotion will grow or shrink total gross profit.
- Categorizing SKUs into inelastic core items vs elastic price-sensitive items.
- Estimating optimal price corridors before running live pricing experiments.

**Sample Prompts (EN / VI):**
- *"Use `dat-unit-price-elasticity-analysis` to execute Estimating Price Elasticity and Margin Impact from Historical Sales for my current project."*
- *"Áp dụng skill `dat-unit-price-elasticity-analysis` (Ước lượng độ co giãn giá và tác động biên lợi nhuận từ dữ liệu bán hàng) cho dự án hiện tại và xuất checklist nghiệm thu."*
- *"Generate the required input template and verification checklist for Estimating Price Elasticity and Margin Impact from Historical Sales."*

## 3. Core Principles & Standards / Nguyên tắc & Tiêu chuẩn

- Control for seasonality, stockouts, and promotions so seasonal demand spikes are not misattributed to price changes.
- Optimize for Gross Profit (Contribution Margin), not unit volume or top-line revenue alone.
- Treat observational elasticity estimates as directional hypotheses to be validated with price tests where feasible.

## 4. Required Inputs / Dữ liệu đầu vào

| Input Field | Requirement & Format |
| :--- | :--- |
| **Historical Sales & Price Log** | Weekly/daily SKU units_sold, realized_unit_price, list_price, and promo flags. |
| **Unit Cost (COGS)** | Variable unit cost and fulfillment cost per SKU to compute gross margin. |
| **Confounding Controls** | Inventory stockout flags, marketing spend, and holiday/seasonal indicators. |
| **Target SKUs or Categories** | Scope of products and candidate price change range (e.g., -10% to +15%). |

**Sample JSON Payload (`input.json`):**
```json
{
  "Historical Sales & Price Log": "<Weekly/daily SKU units_sold, realized_unit_price>",
  "Unit Cost (COGS)": "<Variable unit cost and fulfillment cost per SKU >",
  "Confounding Controls": "<Inventory stockout flags, marketing spend, and h>",
  "Target SKUs or Categories": "<Scope of products and candidate price change ran>"
}
```

## 5. Step-by-Step Workflow / Quy trình thực hiện từng bước

### Step 1: Prepare Clean Price-Quantity Panel
  - Aggregate transactions to SKU-week (or SKU-day) computing weighted average realized price = net_revenue / units_sold.
  - Exclude stockout periods (zero inventory) and zero-unit anomalies where price is undefined.

### Step 2: Check Price Variation and Endogeneity
  - Verify sufficient historical price variance; if price never changed, elasticity cannot be estimated from history.
  - Separate list-price changes from promotional discounts and include week-of-year or month fixed effects.

### Step 3: Fit Log-Log Elasticity Regression
  - Estimate ln(units_sold) = alpha + beta * ln(price) + gamma * controls + epsilon using OLS or hierarchical pooling across similar SKUs.
  - Inspect beta (own-price elasticity), standard error, p-value, and R-squared; flag positive-slope anomalies (likely omitted demand shocks).

### Step 4: Simulate Revenue and Gross Margin Impact
  - Project new units = current_units * (new_price / current_price)^elasticity across candidate price points.
  - Compute projected Revenue and Gross Profit = projected_units * (new_price - unit_cost) to find the profit-maximizing band.

### Step 5: Deliver Pricing Recommendations and Test Plan
  - Rank SKUs by margin upside and confidence interval width.
  - Recommend bounded geo or A/B price tests for high-impact SKUs.

## 6. Rules, Formulas & Guardrails / Quy tắc & Định mức kiểm soát

- Price Elasticity of Demand (E_d) = (% change in Quantity) / (% change in Price) = beta in ln(Q) = a + beta * ln(P).
- Profit-Maximizing Markup (Lerner Index): (P - MC) / P = -1 / E_d (valid when |E_d| > 1).
- Inelastic: |E_d| < 1 (price increase raises revenue); Elastic: |E_d| > 1 (price increase lowers revenue).

## 7. Common Pitfalls & Verification Checklist / Lỗi thường gặp & Checklist nghiệm thu

### Common Pitfalls to Avoid
- [!] Ignoring endogeneity (e.g., raising prices right before peak holiday season makes elasticity look positive).
- [!] Using list price instead of actual realized transaction price after coupons and discounts.
- [!] Extrapolating log-log elasticity to extreme +50% price jumps far outside historical price ranges.

### Verification Checklist
- [ ] SKU-level elasticity table with point estimate, 95% confidence interval, and historical price range.
- [ ] Margin simulation table comparing current vs proposed prices on units, revenue, and gross profit.
- [ ] Diagnostic flags for low-variance or confounded SKUs.
- [ ] Recommended validation test design for top margin opportunities.

## 8. Installation & Repository Layout / Hướng dẫn Cài đặt & Cấu trúc Kho

### Quick Install / Cài đặt nhanh
```bash
git clone https://github.com/vbc-official/dat-unit-price-elasticity-analysis.git
```

- **Antigravity Plugin:** Copy this repository into `%USERPROFILE%\.gemini\config\plugins\dat-unit-price-elasticity-analysis` (Windows) or `~/.gemini/config/plugins/dat-unit-price-elasticity-analysis` (macOS/Linux).
- **Standalone Skill (Antigravity / Claude Code / Codex / Cursor / Gemini CLI):** Copy `skills/dat-unit-price-elasticity-analysis/` into `.agents/skills/dat-unit-price-elasticity-analysis` or `.claude/skills/dat-unit-price-elasticity-analysis`.

### Repository Layout / Cấu trúc tệp
```text
dat-unit-price-elasticity-analysis/
├── SKILL.md                              # Bilingual EN/VI agent instruction specification
├── skills/dat-unit-price-elasticity-analysis/SKILL.md         # Plugin-compatible skill path
├── plugin.json                           # Antigravity plugin manifest
├── README.md                             # Bilingual EN/VI user & SEO guide
└── assets/icon.svg
```

## License / Giấy phép

MIT License - Copyright (c) 2026 Vietnam Enterprise Community Development Co., Ltd. (VBC).
