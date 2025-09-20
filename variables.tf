variable "region" {
  description = "Region"
  default     = "us-east-1"
}

variable "author" {
  description = "Author"
  default     = "kolyaiks"
}

variable "domain_name" {
  description = "Domain name that should exist, will be used to create a custom email"
}

variable "custom_email" {
  description = "Email in custom domain"
}

variable "original_email" {
  description = "Your original email in Gmail or wherever else"
}