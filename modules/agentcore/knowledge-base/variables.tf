variable "name_knowledge_base" {
  type = string
}

variable "name_data_source" {
  type = string
}

variable "bucket_name" {
  description = "Name of the S3 bucket the knowledge base reads from"
  type        = string
}

variable "policy_statements" {
  description = "IAM policy statements of the knowledge base role, e.g. read access to the S3 bucket."
  type = list(object({
    sid       = optional(string)
    effect    = optional(string, "Allow")
    actions   = list(string)
    resources = list(string)
  }))
  default = []
}
