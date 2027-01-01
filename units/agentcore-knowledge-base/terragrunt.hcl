include "root" {
  path = find_in_parent_folders("root.hcl")
}

terraform {
  source                 = "../..//modules/agentcore/knowledge-base"
  update_source_with_cas = true
}

inputs = {
  bucket_name       = values.bucket_name
  policy_statements = try(values.policy_statements, [])
}