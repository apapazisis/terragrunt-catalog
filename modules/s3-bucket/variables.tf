variable "name" {
  description = "Bucket name, or the bucket name prefix when account_regional_namespace is true."
  type        = string
}

variable "account_regional_namespace" {
  description = "Create the bucket in the account regional namespace, named <name>-<account_id>-<region>-an."
  type        = bool
  default     = false
}

variable "force_destroy" {
  type    = bool
  default = false
}

variable "kms_key_arn" {
  type    = string
  default = null
}

variable "versioning_enabled" {
  type    = bool
  default = false
}