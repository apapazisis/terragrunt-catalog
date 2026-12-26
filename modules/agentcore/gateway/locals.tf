locals {
  api_gateway_targets = {
    for target_name, target in var.targets : target_name => target.api_gateway if target.api_gateway != null
  }

  # tool_filter wants one block per path with all its methods,
  # so group the tools of each target by path.
  api_gateway_filters = {
    for target_name, api_gateway in local.api_gateway_targets : target_name => {
      for tool in values(api_gateway.tools) : tool.path => tool.method...
    }
  }
}