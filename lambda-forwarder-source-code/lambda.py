import boto3
import email
import os
import traceback

s3 = boto3.client('s3')
ses = boto3.client('ses', region_name=os.environ['REGION'])

# Your Gmail (or wherever you want mail delivered)
FORWARD_TO = os.environ['FORWARD_TO']

# A verified domain email (must exist in SES identities!)
VERIFIED_SENDER = os.environ.get('c', f"forwarder@{os.environ['DOMAIN']}")

def lambda_handler(event, context):
    print("=== Lambda triggered ===")
    print("Event received:", event)

    try:
        # Extract S3 info
        record = event['Records'][0]['s3']
        bucket = record['bucket']['name']
        key = record['object']['key']
        print(f"Processing S3 object: bucket={bucket}, key={key}")

        # Fetch raw email from S3
        obj = s3.get_object(Bucket=bucket, Key=key)
        raw_email = obj['Body'].read().decode('utf-8')
        print(f"Raw email size: {len(raw_email)} bytes")

        # Parse original message
        msg = email.message_from_string(raw_email)
        original_from = msg.get('From', 'unknown')
        original_to = msg.get('To', 'unknown')
        subject = msg.get('Subject', '(no subject)')

        print(f"Original From: {original_from}")
        print(f"Original To: {original_to}")
        print(f"Original Subject: {subject}")

        # Adjust subject
        if not subject.startswith("[FWD]"):
            subject = f"[FWD] {subject} (from {original_from})"

        # Extract plain text body
        body_text = ""
        if msg.is_multipart():
            for part in msg.walk():
                if part.get_content_type() == "text/plain":
                    body_text = part.get_payload(decode=True).decode(errors="ignore")
                    break
        else:
            body_text = msg.get_payload(decode=True).decode(errors="ignore")

        print(f"Extracted body length: {len(body_text)} chars")

        # Build new message
        new_msg = {
            "Source": VERIFIED_SENDER,  # always SES-verified identity
            "Destination": {"ToAddresses": [FORWARD_TO]},
            "Message": {
                "Subject": {"Data": subject},
                "Body": {
                    "Text": {"Data": body_text}
                }
            },
            "ReplyToAddresses": [original_from]  # reply goes to real sender
        }

        print(f"Sending email via SES to {FORWARD_TO}...")
        response = ses.send_email(**new_msg)
        print("SES send_email response:", response)

        return {"status": "ok", "ses_message_id": response['MessageId']}

    except Exception as e:
        print("Error occurred while processing email:")
        print(str(e))
        traceback.print_exc()
        raise