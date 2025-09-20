output "ses_smtp_server" {
  value = "email-smtp.${var.region}.amazonaws.com" ## check in your SES -> SMTP settings
}

output "ses_smtp_server_port" {
  value = "587"
}

## SMTP user credentials that would be used on Gmail side to send emails on SES behalf
output "ses_smtp_user_username" {
  value = nonsensitive(aws_iam_access_key.ses_smtp_access_key.id) # just for testing purposes, shouldn't be done in prod
}

output "ses_smtp_user_password" {
  value = nonsensitive(aws_iam_access_key.ses_smtp_access_key.ses_smtp_password_v4) # just for testing purposes, shouldn't be done in prod
}