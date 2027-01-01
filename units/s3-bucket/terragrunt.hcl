include "root" {
  path = find_in_parent_folders("root.hcl")
}

terraform {
  source                 = "../..//modules/s3-bucket"
  update_source_with_cas = true
}

inputs = {
  name                       = values.name
  account_regional_namespace = try(values.account_regional_namespace, false)
  force_destroy              = try(values.force_destroy, false)
  kms_key_arn                = try(values.kms_key_arn, null)
  versioning_enabled         = try(values.versioning_enabled, false)
}