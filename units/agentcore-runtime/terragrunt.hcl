include "root" {
  path = find_in_parent_folders("root.hcl")
}

terraform {
  source                 = "../..//modules/agentcore/runtime"
  update_source_with_cas = true
}

# inputs = {
#   inline_policies = {
#     AriaGatewayInvoke = [
#       {
#         sid       = "InvokeGateways"
#         actions   = ["bedrock-agentcore:InvokeGateway"]
#         resources = [dependency.agentcore-gateway.outputs.gateway_arn]
#       }
#     ]
#   }
# }
