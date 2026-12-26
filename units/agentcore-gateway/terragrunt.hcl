include "root" {
  path = find_in_parent_folders("root.hcl")
}

terraform {
  source                 = "../..//modules/agentcore/gateway"
  update_source_with_cas = true
}

inputs = {
  name        = values.name
  description = try(values.description, {}) 
}
