locals {
  account_regional_suffix = "${data.aws_caller_identity.current.account_id}-${data.aws_region.current.region}-an"
  bucket_name             = var.account_regional_namespace ? "${var.name}-${local.account_regional_suffix}" : var.name
}
