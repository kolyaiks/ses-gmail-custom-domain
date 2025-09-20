## IAM role that SES will use to write to S3
resource "aws_iam_role" "ses_inbox_role" {
  name_prefix = "ses-inbox"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "ses.amazonaws.com"
        }
      },
    ]
  })
  description = "IAM role that SES will assume to write emails to S3 bucket"
}

resource "aws_iam_role_policy" "ses_inbox_policy" {
  name_prefix = "write_to_inbox_s3_bucket"
  role        = aws_iam_role.ses_inbox_role.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = [
          "s3:PutObject"
        ]
        Effect = "Allow"
        Resource = [
          "${aws_s3_bucket.incoming_email_bucket.arn}/*",
          aws_s3_bucket.incoming_email_bucket.arn
        ]
      },
    ]
  })
}

## IAM user that will be used in Gmail to send on his behalf
resource "aws_iam_user" "ses_smtp_user" {
  name = "ses-smtp-user"
}

data "aws_iam_policy_document" "ses_send_email_policy" {
  statement {
    actions   = ["ses:SendRawEmail"]
    resources = ["*"]
  }
}

resource "aws_iam_policy" "ses_send_email_policy" {
  name   = "SES-SendEmailPolicy"
  policy = data.aws_iam_policy_document.ses_send_email_policy.json
}

resource "aws_iam_user_policy_attachment" "ses_user_policy_attachment" {
  user       = aws_iam_user.ses_smtp_user.name
  policy_arn = aws_iam_policy.ses_send_email_policy.arn
}

resource "aws_iam_access_key" "ses_smtp_access_key" {
  user = aws_iam_user.ses_smtp_user.name
}



