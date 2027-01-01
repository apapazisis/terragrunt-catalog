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

  data_source_configuration      = try(values.data_source_configuration, null)
  vector_ingestion_configuration = try(values.vector_ingestion_configuration, null)
  data_source_description        = try(values.data_source_description, null)
  data_deletion_policy           = try(values.data_deletion_policy, null)
  data_source_kms_key_arn        = try(values.data_source_kms_key_arn, null)
}