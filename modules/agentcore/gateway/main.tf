resource "aws_bedrockagentcore_gateway" "this" {
  name        = var.name
  description = var.description
  role_arn    = aws_iam_role.this.arn

  protocol_type = "MCP"
  protocol_configuration {
    mcp {
      supported_versions = var.protocol_versions
    }
  }

  authorizer_type = var.authorizer_type

  dynamic "authorizer_configuration" {
    for_each = var.authorizer_type == "CUSTOM_JWT" ? [var.jwt_authorizer] : []
    content {
      custom_jwt_authorizer {
        discovery_url    = authorizer_configuration.value.discovery_url
        allowed_audience = authorizer_configuration.value.allowed_audience
        allowed_clients  = authorizer_configuration.value.allowed_clients
      }
    }
  }
}

resource "aws_bedrockagentcore_gateway_target" "this" {
  for_each = var.targets

  name               = each.key
  description        = each.value.description
  gateway_identifier = aws_bedrockagentcore_gateway.this.gateway_id

  target_configuration {
    mcp {
      dynamic "api_gateway" {
        for_each = each.value.api_gateway[*]
        content {
          rest_api_id = api_gateway.value.rest_api_id
          stage       = api_gateway.value.stage

          api_gateway_tool_configuration {
            dynamic "tool_filter" {
              for_each = local.api_gateway_filters[each.key]
              content {
                filter_path = tool_filter.key
                methods     = distinct(tool_filter.value)
              }
            }

            dynamic "tool_override" {
              for_each = api_gateway.value.tools
              content {
                name        = tool_override.key
                path        = tool_override.value.path
                method      = tool_override.value.method
                description = tool_override.value.description
              }
            }
          }
        }
      }
    }
  }

  depends_on = [aws_iam_role_policy.api_invoke]
}
