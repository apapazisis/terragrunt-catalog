include "root" {
  path = find_in_parent_folders("root.hcl")
}

terraform {
  source = "../..//modules/apigw-rest-api"
}

inputs = {
  name = values.name
}