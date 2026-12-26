include "root" {
  path = find_in_parent_folders("root.hcl")
}

terraform {
  source = "../..//modules/apigw-route"
}

inputs = {
  path_part              = values.path_part
  http_method            = values.http_method
  operation_name         = values.operation_name
}
