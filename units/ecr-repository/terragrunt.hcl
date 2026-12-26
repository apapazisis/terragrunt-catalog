include "root" {
  path = find_in_parent_folders("root.hcl")
}

terraform {
  source                 = "../..//modules/ecr-repository"
  update_source_with_cas = true
}

inputs = {
  name                 = values.name
  image_tag_mutability = values.image_tag_mutability
  force_delete         = values.force_delete
  scan_on_push         = values.scan_on_push
}