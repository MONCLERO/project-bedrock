
# =======================================
# PROJECT BEDROCK AWS BUDGET
# =======================================

resource "aws_budgets_budget" "bedrock" {
  count = var.use_emulator ? 0 : 1

  name         = "${var.project_prefix}-budget"
  budget_type  = "COST"
  limit_amount = "20"
  limit_unit   = "USD"
  time_unit    = "MONTHLY"

  cost_filter {
    name = "TagKeyValue"

    values = [
      "Project$barakat-2026-capstone"
    ]
  }

  dynamic "notification" {
    for_each = var.budget_notification_email == null || var.budget_notification_email == "" ? [] : [var.budget_notification_email]

    iterator = budget_notification

    content {
      comparison_operator        = "GREATER_THAN"
      threshold                  = 80
      threshold_type             = "PERCENTAGE"
      notification_type          = "ACTUAL"
      subscriber_email_addresses = [budget_notification.value]
    }
  }

  tags = {
    Name = "${var.project_prefix}-budget"
  }
}
