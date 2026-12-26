variable "name" {
  description = "Gateway name. Also used as the prefix of the IAM role name."
  type        = string
}

variable "description" {
  type    = string
  default = null
}

variable "protocol_versions" {
  description = "MCP protocol versions the gateway supports."
  type        = list(string)
  default     = ["2025-11-25", "2026-07-28"]
}

variable "authorizer_type" {
  description = "How inbound callers are authenticated: AWS_IAM or CUSTOM_JWT."
  type        = string
  default     = "AWS_IAM"

  validation {
    condition     = contains(["AWS_IAM", "CUSTOM_JWT"], var.authorizer_type)
    error_message = "authorizer_type must be AWS_IAM or CUSTOM_JWT."
  }
}

variable "jwt_authorizer" {
  description = "Required when authorizer_type is CUSTOM_JWT."
  type = object({
    discovery_url    = string
    allowed_audience = optional(list(string))
    allowed_clients  = optional(list(string))
  })
  default = null

  validation {
    condition     = var.authorizer_type != "CUSTOM_JWT" || var.jwt_authorizer != null
    error_message = "jwt_authorizer is required when authorizer_type is CUSTOM_JWT."
  }
}

variable "targets" {
  description = <<-EOT
    What the gateway exposes as MCP tools, keyed by target name. Each target sets
    exactly one target type; api_gateway is the only one supported for now.
    Each entry in tools is keyed by the tool name the agent sees.
  EOT
  type = map(object({
    description = optional(string)

    api_gateway = optional(object({
      rest_api_id = string
      stage       = string
      tools = map(object({
        path        = string
        method      = string
        description = optional(string)
      }))
    }))
  }))
  default = {}

  validation {
    condition = alltrue([
      for target in values(var.targets) :
      length([for config in [target.api_gateway] : config if config != null]) == 1
    ])
    error_message = "Each target must set exactly one target type: api_gateway."
  }
}
