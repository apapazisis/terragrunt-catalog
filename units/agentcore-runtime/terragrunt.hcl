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

# inputs = {
#   ecr_repository_url  = dependency.ecr.outputs.ecr_repository_url
#   ecr_repository_name = dependency.ecr.outputs.ecr_repository_name

#   managed_policy_arns = [
#     "arn:aws:iam::aws:policy/AmazonBedrockFullAccess",
#     "arn:aws:iam::aws:policy/BedrockAgentCoreFullAccess",
#     "arn:aws:iam::aws:policy/CloudWatchLogsFullAccess",
#     "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryReadOnly",
#   ]
# }
