#!/usr/bin/env bash
set -euo pipefail

SKILL_ID="214"
SKILL_SLUG="dat-unit-price-elasticity-analysis"
REPO_URL="https://github.com/vbc-official/dat-unit-price-elasticity-analysis.git"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

show_help() {
  cat <<EOF
Usage: bash scripts/quickstart.sh [--info | --inputs | --checklist | --template FILE | --validate FILE | --install DIR]
Skill: [${SKILL_ID}] ${SKILL_SLUG}
EOF
}

show_info() {
  printf 'Skill ID: %s\n' "${SKILL_ID}"
  printf 'Slug:     %s\n' "${SKILL_SLUG}"
  printf 'Repo:     %s\n' "${REPO_URL}"
}

show_inputs() {
  printf 'Required inputs for %s:\n' "${SKILL_SLUG}"
  printf '  - %s: %s\n' "Historical Sales & Price Log" "Weekly/daily SKU units_sold, realized_unit_price, list_price, and promo flags."
  printf '  - %s: %s\n' "Unit Cost (COGS)" "Variable unit cost and fulfillment cost per SKU to compute gross margin."
  printf '  - %s: %s\n' "Confounding Controls" "Inventory stockout flags, marketing spend, and holiday/seasonal indicators."
  printf '  - %s: %s\n' "Target SKUs or Categories" "Scope of products and candidate price change range (e.g., -10% to +15%)."
}

show_checklist() {
  printf 'Verification checklist for %s:\n' "${SKILL_SLUG}"
  printf '%s\n' "1. [ ] SKU-level elasticity table with point estimate, 95% confidence interval, and historical price range."
  printf '%s\n' "2. [ ] Margin simulation table comparing current vs proposed prices on units, revenue, and gross profit."
  printf '%s\n' "3. [ ] Diagnostic flags for low-variance or confounded SKUs."
  printf '%s\n' "4. [ ] Recommended validation test design for top margin opportunities."
}

MODE="${1:---info}"
case "${MODE}" in
  --help|-h) show_help ;;
  --info) show_info ;;
  --inputs) show_inputs ;;
  --checklist) show_checklist ;;
  --playbook)
    printf 'Workflow Playbook for %s:\n' "${SKILL_SLUG}"
  printf '%s\n' "1. Prepare Clean Price-Quantity Panel"
  printf '   - %s\n' "Aggregate transactions to SKU-week (or SKU-day) computing weighted average realized price = net_revenue / units_sold."
  printf '   - %s\n' "Exclude stockout periods (zero inventory) and zero-unit anomalies where price is undefined."
  printf '%s\n' "2. Check Price Variation and Endogeneity"
  printf '   - %s\n' "Verify sufficient historical price variance; if price never changed, elasticity cannot be estimated from history."
  printf '   - %s\n' "Separate list-price changes from promotional discounts and include week-of-year or month fixed effects."
  printf '%s\n' "3. Fit Log-Log Elasticity Regression"
  printf '   - %s\n' "Estimate ln(units_sold) = alpha + beta * ln(price) + gamma * controls + epsilon using OLS or hierarchical pooling across similar SKUs."
  printf '   - %s\n' "Inspect beta (own-price elasticity), standard error, p-value, and R-squared; flag positive-slope anomalies (likely omitted demand shocks)."
  printf '%s\n' "4. Simulate Revenue and Gross Margin Impact"
  printf '   - %s\n' "Project new units = current_units * (new_price / current_price)^elasticity across candidate price points."
  printf '   - %s\n' "Compute projected Revenue and Gross Profit = projected_units * (new_price - unit_cost) to find the profit-maximizing band."
  printf '%s\n' "5. Deliver Pricing Recommendations and Test Plan"
  printf '   - %s\n' "Rank SKUs by margin upside and confidence interval width."
  printf '   - %s\n' "Recommend bounded geo or A/B price tests for high-impact SKUs."
    printf '\nRules & Guardrails:\n'
  printf '  * %s\n' "Price Elasticity of Demand (E_d) = (% change in Quantity) / (% change in Price) = beta in ln(Q) = a + beta * ln(P)."
  printf '  * %s\n' "Profit-Maximizing Markup (Lerner Index): (P - MC) / P = -1 / E_d (valid when |E_d| > 1)."
  printf '  * %s\n' "Inelastic: |E_d| < 1 (price increase raises revenue); Elastic: |E_d| > 1 (price increase lowers revenue)."
    ;;
  --template)
    OUT_FILE="${2:-input-template.json}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --template "${OUT_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --template "${OUT_FILE}"; fi
    ;;
  --validate)
    IN_FILE="${2:?Missing input JSON file path}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --validate "${IN_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --validate "${IN_FILE}"; fi
    ;;
  --install)
    TARGET_DIR="${2:-.agents/skills/${SKILL_SLUG}}"
    git clone "${REPO_URL}" "${TARGET_DIR}"
    ;;
  *)
    show_help
    exit 1
    ;;
esac
