include "root" {
  path = find_in_parent_folders("root.hcl")
}

terraform {
  source                 = "../..//modules/apigw-stage"
  update_source_with_cas = true
}

inputs = {
  stage_name = values.stage_name
}