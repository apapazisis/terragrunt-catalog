include "root" {
  path = find_in_parent_folders("root.hcl")
}

terraform {
  source                 = "../..//modules/agentcore/knowledge-base"
  update_source_with_cas = true
}

inputs = {
  name_knowledge_base          = values.name_knowledge_base
  name_data_source             = try(values.name_data_source, null)
  bucket_name                  = try(values.bucket_name, null)
  policy_statements            = try(values.policy_statements, [])
  knowledge_base_configuration = try(values.knowledge_base_configuration, null)
  storage_configuration        = try(values.storage_configuration, null)
}