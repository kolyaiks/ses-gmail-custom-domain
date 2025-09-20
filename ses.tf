## SES domain identity
resource "aws_ses_domain_identity" "identity" {
  domain = var.domain_name
}

## SES domain identity DKIM setup
resource "aws_ses_domain_dkim" "dkim" {
  domain = aws_ses_domain_identity.identity.domain
}

## SES Email Receiving Rule Set
resource "aws_ses_receipt_rule_set" "ses_rule_set" {
  rule_set_name = "ses-to-s3-rule-set"
}

### SES Rule to send incoming messages to S3
resource "aws_ses_receipt_rule" "ses_rule_set_rule" {
  name          = "ses-to-s3-rule"
  rule_set_name = aws_ses_receipt_rule_set.ses_rule_set.rule_set_name
  recipients    = [var.custom_email]
  enabled       = true
  scan_enabled  = true

  s3_action {
    bucket_name  = aws_s3_bucket.incoming_email_bucket.id
    position     = 1
    iam_role_arn = aws_iam_role.ses_inbox_role.arn
  }
}

## Activating rule set
resource "aws_ses_active_receipt_rule_set" "ses_rule_set" {
  rule_set_name = aws_ses_receipt_rule_set.ses_rule_set.rule_set_name
}

