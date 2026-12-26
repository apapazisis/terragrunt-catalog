include "root" {
  path = find_in_parent_folders("root.hcl")
}

terraform {
  source                 = "../..//modules/lambda"
  update_source_with_cas = true
}

inputs = {
  name        = values.name
  source_file = values.source_file
  output_path = values.output_path
}