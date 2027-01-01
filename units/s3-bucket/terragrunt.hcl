include "root" {
  path = find_in_parent_folders("root.hcl")
}

terraform {
  source                 = "../..//modules/s3-bucket"
  update_source_with_cas = true
}

inputs = {
  name               = values.name
  force_destroy      = values.force_destroy
  kms_key_arn        = values.kms_key_arn
  versioning_enabled = values.versioning_enabled
}