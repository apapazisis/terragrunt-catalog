include "root" {
  path = find_in_parent_folders("root.hcl")
}

terraform {
  source                 = "../..//modules/agentcore/gateway"
  update_source_with_cas = true
}

inputs = {
  name              = values.name
  description       = try(values.description, null)
  protocol_versions = try(values.protocol_versions, ["2025-11-25", "2026-07-28"])
  authorizer_type   = try(values.authorizer_type, "AWS_IAM")
  jwt_authorizer    = try(values.jwt_authorizer, null)
  targets           = try(values.targets, {})
}
