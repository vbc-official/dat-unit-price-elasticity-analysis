#!/usr/bin/env python3
"""Python runner and input validator for dat-unit-price-elasticity-analysis."""

import argparse
import json
import sys
from pathlib import Path
from typing import Any, Dict, List

SKILL_SPEC: Dict[str, Any] = json.loads(r"""{
  "id": "214",
  "slug": "dat-unit-price-elasticity-analysis",
  "title": "Estimating Price Elasticity and Margin Impact from Historical Sales",
  "description": "Estimates product price elasticity of demand from historical transaction and pricing data using log-log regression with seasonality controls, and simulates revenue and gross margin tradeoffs.",
  "category": "Data Analytics & Spreadsheets",
  "language": "en",
  "nd30Compliant": false,
  "inputsRequired": [
    {
      "field": "Historical Sales & Price Log",
      "detail": "Weekly/daily SKU units_sold, realized_unit_price, list_price, and promo flags."
    },
    {
      "field": "Unit Cost (COGS)",
      "detail": "Variable unit cost and fulfillment cost per SKU to compute gross margin."
    },
    {
      "field": "Confounding Controls",
      "detail": "Inventory stockout flags, marketing spend, and holiday/seasonal indicators."
    },
    {
      "field": "Target SKUs or Categories",
      "detail": "Scope of products and candidate price change range (e.g., -10% to +15%)."
    }
  ],
  "workflowSteps": [
    {
      "stepTitle": "Prepare Clean Price-Quantity Panel",
      "actions": [
        "Aggregate transactions to SKU-week (or SKU-day) computing weighted average realized price = net_revenue / units_sold.",
        "Exclude stockout periods (zero inventory) and zero-unit anomalies where price is undefined."
      ]
    },
    {
      "stepTitle": "Check Price Variation and Endogeneity",
      "actions": [
        "Verify sufficient historical price variance; if price never changed, elasticity cannot be estimated from history.",
        "Separate list-price changes from promotional discounts and include week-of-year or month fixed effects."
      ]
    },
    {
      "stepTitle": "Fit Log-Log Elasticity Regression",
      "actions": [
        "Estimate ln(units_sold) = alpha + beta * ln(price) + gamma * controls + epsilon using OLS or hierarchical pooling across similar SKUs.",
        "Inspect beta (own-price elasticity), standard error, p-value, and R-squared; flag positive-slope anomalies (likely omitted demand shocks)."
      ]
    },
    {
      "stepTitle": "Simulate Revenue and Gross Margin Impact",
      "actions": [
        "Project new units = current_units * (new_price / current_price)^elasticity across candidate price points.",
        "Compute projected Revenue and Gross Profit = projected_units * (new_price - unit_cost) to find the profit-maximizing band."
      ]
    },
    {
      "stepTitle": "Deliver Pricing Recommendations and Test Plan",
      "actions": [
        "Rank SKUs by margin upside and confidence interval width.",
        "Recommend bounded geo or A/B price tests for high-impact SKUs."
      ]
    }
  ],
  "rules": [
    "Price Elasticity of Demand (E_d) = (% change in Quantity) / (% change in Price) = beta in ln(Q) = a + beta * ln(P).",
    "Profit-Maximizing Markup (Lerner Index): (P - MC) / P = -1 / E_d (valid when |E_d| > 1).",
    "Inelastic: |E_d| < 1 (price increase raises revenue); Elastic: |E_d| > 1 (price increase lowers revenue)."
  ],
  "pitfalls": [
    "Ignoring endogeneity (e.g., raising prices right before peak holiday season makes elasticity look positive).",
    "Using list price instead of actual realized transaction price after coupons and discounts.",
    "Extrapolating log-log elasticity to extreme +50% price jumps far outside historical price ranges."
  ],
  "checklist": [
    "SKU-level elasticity table with point estimate, 95% confidence interval, and historical price range.",
    "Margin simulation table comparing current vs proposed prices on units, revenue, and gross profit.",
    "Diagnostic flags for low-variance or confounded SKUs.",
    "Recommended validation test design for top margin opportunities."
  ]
}""")


def build_template() -> Dict[str, str]:
    """Create starter JSON keyed by every required field."""
    return {item["field"]: "" for item in SKILL_SPEC["inputsRequired"]}


def validate_payload(payload: Dict[str, Any]) -> Dict[str, Any]:
    """Validate input JSON against required fields."""
    missing: List[str] = []
    present: List[str] = []
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        val = payload.get(field)
        if val is None or (isinstance(val, str) and not val.strip()):
            missing.append(field)
        else:
            present.append(field)
    total = len(SKILL_SPEC["inputsRequired"])
    score = round((len(present) / total) * 100, 1) if total else 100.0
    return {
        "skill": SKILL_SPEC["slug"],
        "ready": len(missing) == 0,
        "readinessPercent": score,
        "presentFields": present,
        "missingFields": missing,
    }


def render_runbook(payload: Dict[str, Any]) -> str:
    """Render structured Markdown runbook from supplied inputs."""
    lines = [
        f"# Runbook: [{SKILL_SPEC['id']}] {SKILL_SPEC['title']}",
        f"- Category: {SKILL_SPEC['category']}",
        "",
        "## Provided Inputs",
    ]
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        lines.append(f"- **{field}**: {payload.get(field, '<missing>')}")
    lines.append("")
    lines.append("## Workflow Steps")
    for idx, step in enumerate(SKILL_SPEC["workflowSteps"], start=1):
        lines.append(f"{idx}. **{step['stepTitle']}**")
        for act in step["actions"]:
            lines.append(f"   - {act}")
    lines.append("")
    lines.append("## Checklist")
    for chk in SKILL_SPEC["checklist"]:
        lines.append(f"- [ ] {chk}")
    return "\n".join(lines)


def main() -> int:
    parser = argparse.ArgumentParser(description=f"Runner for {SKILL_SPEC['slug']}")
    parser.add_argument("--info", action="store_true")
    parser.add_argument("--checklist", action="store_true")
    parser.add_argument("--template", metavar="FILE")
    parser.add_argument("--validate", metavar="FILE")
    parser.add_argument("--runbook", metavar="FILE")
    args = parser.parse_args()

    if args.template:
        out_path = Path(args.template)
        out_path.write_text(json.dumps(build_template(), indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
        print(f"Wrote starter input template to {out_path}")
        return 0
    if args.validate:
        data = json.loads(Path(args.validate).read_text(encoding="utf-8"))
        report = validate_payload(data)
        print(json.dumps(report, indent=2, ensure_ascii=False))
        return 0 if report["ready"] else 2
    if args.runbook:
        data = json.loads(Path(args.runbook).read_text(encoding="utf-8"))
        print(render_runbook(data))
        return 0
    if args.checklist:
        for idx, chk in enumerate(SKILL_SPEC["checklist"], start=1):
            print(f"{idx}. [ ] {chk}")
        return 0

    print(json.dumps({
        "id": SKILL_SPEC["id"],
        "slug": SKILL_SPEC["slug"],
        "title": SKILL_SPEC["title"],
        "category": SKILL_SPEC["category"],
        "requiredInputCount": len(SKILL_SPEC["inputsRequired"]),
        "workflowStepCount": len(SKILL_SPEC["workflowSteps"]),
    }, indent=2, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    sys.exit(main())
