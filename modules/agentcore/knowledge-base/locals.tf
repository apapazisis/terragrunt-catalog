locals {
  knowledge_base_type = var.knowledge_base_configuration.type

  # KENDRA has no entry: the Kendra index brings its own data sources.
  data_source_type = try({
    MANAGED = "MANAGED_KNOWLEDGE_BASE_CONNECTOR"
    VECTOR  = "S3"
    SQL     = "REDSHIFT_METADATA"
  }[local.knowledge_base_type], null)
}
