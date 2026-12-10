import requests
import json
import sys

from pathlib import Path


# 1. Project folders

base_path = Path(__file__).resolve().parent.parent

reports_path = base_path / 'Reports'

prompt_path = (
    base_path / 'Prompts' /
    'weekly_summary_prompt.txt'
)


# 2. Find the latest KPI report

json_files = sorted(
    reports_path.glob('Weekly_KPIs_*.json')
)

if not json_files:
    raise FileNotFoundError(
        "No KPI report found. Run main.py first."
    )

latest_report = json_files[-1]

print("Reading:", latest_report.name)


# 3. Read KPI report

report_data = json.loads(
    latest_report.read_text(encoding='utf-8')
)

if report_data['validation_status'] != 'passed':
    raise ValueError("KPI validation failed")

print("KPI validation status: PASSED")

metrics = report_data['metrics']

warnings = report_data.get('warnings', [])


# 4. Read AI prompt

prompt = prompt_path.read_text(
    encoding='utf-8-sig'
)


# 5. Approved business actions

approved_actions = {

    "VERIFY_DATA":
        "Verify source data completeness.",

    "PAYMENT_RECOVERY":
        "Reconcile failed payments against invoices "
        "and identify eligible recovery cases.",

    "REVENUE_REVIEW":
        "Investigate weekly revenue changes.",

    "RENTAL_RENEWAL":
        "Review rental closures and renewal opportunities.",

    "BILLING_REVIEW":
        "Investigate post-closure payment records.",

    "DEMAND_PLANNING":
        "Review inventory and delivery requirements "
        "using validated demand forecasts."
}


# 6. Prepare AI input

ai_input = {

    "metrics": metrics,

    "warnings": warnings,

    "approved_actions": approved_actions
}


# 7. AI response validation function

def validate_ai_response(result):

    if not isinstance(result, dict):
        return False

    if set(result.keys()) != {"action_ids"}:
        return False

    actions = result["action_ids"]

    if not isinstance(actions, list):
        return False

    if len(actions) != 3:
        return False

    if not all(isinstance(a, str) for a in actions):
        return False

    if len(set(actions)) != 3:
        return False

    return all(
        action in approved_actions
        for action in actions
    )


# 8. Test incorrect AI output

if "--test-invalid" in sys.argv:

    fake_response = {
        "action_ids": [
            "VERIFY_DATA",
            "FAKE_ACTION",
            "BILLING_REVIEW"
        ],
        "collected_revenue": 999999
    }

    if not validate_ai_response(fake_response):

        print("Invalid AI response rejected")
        print("Report publication blocked")

    else:
        raise ValueError("Validation test failed")

    sys.exit(0)


# 9. Connect to Ollama

url = "http://localhost:11434/api/generate"

payload = {

    "model": "qwen2.5:1.5b",

    "prompt": prompt + "\n\n" + json.dumps(ai_input),

    "format": "json",

    "stream": False,

    "options": {
        "temperature": 0.1
    }
}


# 10. Generate AI recommendations

try:

    print("Generating local AI recommendations...")

    response = requests.post(
        url,
        json=payload,
        timeout=300
    )

    response.raise_for_status()

    ai_text = response.json()["response"]

    print("\nRaw AI response:")
    print(ai_text)

    ai_result = json.loads(ai_text)

    if not validate_ai_response(ai_result):
        raise ValueError("Invalid AI response")

    selected_actions = ai_result["action_ids"]

    generation_mode = "Local AI - Ollama Qwen 2.5"

    print("AI response validation passed")


# 11. Fallback if AI fails

except Exception as error:

    print("AI error:", type(error).__name__)

    print("Using rule-based fallback")

    selected_actions = [
        "VERIFY_DATA",
        "PAYMENT_RECOVERY",
        "REVENUE_REVIEW"
    ]

    generation_mode = "Rule-based fallback"


# 12. Prepare executive report

report_lines = [

    "CITYFURNISH - WEEKLY BUSINESS REVIEW",

    "=" * 50,

    f"Reporting start: {metrics['week_start']}",

    f"Reporting end: {metrics['week_end']}",

    f"Generation mode: {generation_mode}",

    "",

    "WEEKLY BUSINESS KPIs",

    "-" * 50
]


# 13. Insert SQL-verified numerical values

currency_metrics = [
    "collected_revenue",
    "failed_payment_value"
]

percentage_metrics = [
    "payment_success_rate",
    "wow_revenue_growth",
    "post_closure_payment_rate"
]

for key, value in metrics.items():

    if key in ["week_start", "week_end"]:
        continue

    label = key.replace("_", " ").title()

    if value is None:

        formatted_value = "N/A"

    elif key in currency_metrics:

        formatted_value = f"INR {value:,.2f}"

    elif key in percentage_metrics:

        formatted_value = f"{value:.2f}%"

    else:

        formatted_value = str(value)

    report_lines.append(
        f"{label}: {formatted_value}"
    )


# 14. Include data quality warnings

report_lines.extend([
    "",
    "DATA QUALITY WARNINGS",
    "-" * 50
])

if warnings:

    for warning in warnings:

        report_lines.append(f"- {warning}")

else:

    report_lines.append("No warnings recorded")


# 15. Include validated recommendations

report_lines.extend([
    "",
    "RECOMMENDED BUSINESS ACTIONS",
    "-" * 50
])

for number, action in enumerate(
    selected_actions,
    start=1
):

    report_lines.append(
        f"{number}. {approved_actions[action]}"
    )


# 16. Include limitations

report_lines.extend([

    "",

    "IMPORTANT LIMITATIONS",

    "Failed payment amounts are not confirmed debt.",

    "Missing rental starts may indicate incomplete data.",

    "Numerical values originate from SQL results.",

    "",

    "END OF REPORT"
])


# 17. Save final report

final_report = "\n".join(report_lines)

week_end = metrics["week_end"]

output_path = reports_path / (
    f"Executive_Summary_{week_end}.txt"
)

output_path.write_text(
    final_report,
    encoding="utf-8"
)

print("\n" + final_report)

print("\nReport saved:", output_path)

print("Summary generation completed successfully")