# AWS SES -> Gmail using Terraform 

This is the Terraform configuration to create an email address in your personal AWS Route53 domain that will be backed by your Gmail (or any other) email account without a need to have an email server.

![Default output](https://github.com/kolyaiks/ses-gmail-custom-domain/blob/main/diagram.drawio.png)

### Deployment process

1. Setting up AWS credentials in console:

    ```shell
    $Env:AWS_ACCESS_KEY_ID="<your_access_key_here>"
    $Env:AWS_SECRET_ACCESS_KEY="<your_secret_key_here>"
    $Env:AWS_DEFAULT_REGION="<your_region_here>"
    ```
2. Setting up your S3 bucket in `provider.tf` to store your TF state:

   ```shell
    backend "s3" {
    bucket = "<put_your_bucket_here>" 
    key    = "ses-gmail-custom-domain/terraform.tfstate" # feel free to update the prefix and the name
    region = "us-east-1" # change the region if needed
    }
   ```

3. Setting up your variables using `**.auto.tfvars` or any other way:

    ```shell
    author         = "<your_name_here>"
    domain_name    = "<domain_that_you_own>"
    custom_email   = "<email_address_in_this_domain_you_want_to_create>"
    original_email = "<email_address_in_gmail_that_will_be_used_to_forward_messages_to_it>"
    ```

4. Terraform plan in the console:
    
    ```shell
   terraform plan
   ```

5. Terraform apply in the console:

    ```shell
   terraform apply
   ```

6. Once you're done with the AWS part you'll need to setup the Gmail part:
    - Gmail -> Settings -> Accounts and Import -> Send mail as
    - Add your address (johndoe@example.com)
    - Use SMTP settings from Terraform output
    - When replying to a message: Reply from the same address the message was sent to
