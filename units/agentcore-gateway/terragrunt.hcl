include "root" {
  path = find_in_parent_folders("root.hcl")
}

terraform {
  source                 = "../..//modules/agentcore/gateway"
  update_source_with_cas = true
}

inputs = {
  name        = "shopsmart-gateway"
  description = "Exposes the ShopSmart backend API to Aria as MCP tools"
}
