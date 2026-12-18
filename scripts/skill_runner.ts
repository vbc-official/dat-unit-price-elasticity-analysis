import fs from "node:fs";
import path from "node:path";

export interface SkillInputSpec {
  field: string;
  detail: string;
}

export interface WorkflowStepSpec {
  stepTitle: string;
  actions: string[];
}

export interface SkillSpecification {
  id: string;
  slug: string;
  title: string;
  description: string;
  category: string;
  language: string;
  inputsRequired: SkillInputSpec[];
  workflowSteps: WorkflowStepSpec[];
  rules: string[];
  pitfalls: string[];
  checklist: string[];
}

export interface ValidationSummary {
  slug: string;
  ready: boolean;
  readinessPercent: number;
  presentFields: string[];
  missingFields: string[];
}

export const SKILL_SPEC: SkillSpecification = {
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
};

export function createInputTemplate(): Record<string, string> {
  const template: Record<string, string> = {};
  for (const item of SKILL_SPEC.inputsRequired) {
    template[item.field] = "";
  }
  return template;
}

export function validateSkillInput(payload: Record<string, unknown>): ValidationSummary {
  const presentFields: string[] = [];
  const missingFields: string[] = [];
  for (const item of SKILL_SPEC.inputsRequired) {
    const raw = payload[item.field];
    const hasValue = raw !== undefined && raw !== null && String(raw).trim().length > 0;
    if (hasValue) presentFields.push(item.field);
    else missingFields.push(item.field);
  }
  const total = SKILL_SPEC.inputsRequired.length;
  const readinessPercent = total > 0 ? Math.round((presentFields.length / total) * 1000) / 10 : 100;
  return { slug: SKILL_SPEC.slug, ready: missingFields.length === 0, readinessPercent, presentFields, missingFields };
}

function runCli(): void {
  const args = process.argv.slice(2);
  if (args.includes("--checklist")) {
    console.log(SKILL_SPEC.checklist.map((item, idx) => `${idx + 1}. [ ] ${item}`).join("\n"));
    return;
  }
  const tplIdx = args.indexOf("--template");
  if (tplIdx !== -1 && args[tplIdx + 1]) {
    const outPath = path.resolve(args[tplIdx + 1]);
    fs.writeFileSync(outPath, JSON.stringify(createInputTemplate(), null, 2) + "\n", "utf8");
    console.log("Wrote template:", outPath);
    return;
  }
  const valIdx = args.indexOf("--validate");
  if (valIdx !== -1 && args[valIdx + 1]) {
    const parsed = JSON.parse(fs.readFileSync(path.resolve(args[valIdx + 1]), "utf8")) as Record<string, unknown>;
    const result = validateSkillInput(parsed);
    console.log(JSON.stringify(result, null, 2));
    if (!result.ready) process.exitCode = 2;
    return;
  }
  console.log(JSON.stringify({
    id: SKILL_SPEC.id,
    slug: SKILL_SPEC.slug,
    title: SKILL_SPEC.title,
    category: SKILL_SPEC.category,
    inputs: SKILL_SPEC.inputsRequired.map((x) => x.field),
  }, null, 2));
}

if (process.argv[1] && process.argv[1].endsWith("skill_runner.ts")) {
  runCli();
}
