locals {
  knowledge_base_type = var.knowledge_base_configuration.type

  # Without data_source_configuration, documents are read from bucket_name.
  # KENDRA gets no data source: the Kendra index brings its own.
  data_source_configuration = var.data_source_configuration != null ? var.data_source_configuration : {
    type = lookup({
      MANAGED = "MANAGED_KNOWLEDGE_BASE_CONNECTOR"
      VECTOR  = "S3"
      SQL     = "REDSHIFT_METADATA"
    }, local.knowledge_base_type, null)

    managed_knowledge_base_connector_configuration = local.knowledge_base_type != "MANAGED" ? null : {
      connector_parameters = jsonencode({
        type    = "S3"
        version = "1"
        connectionConfiguration = {
          bucketName           = var.bucket_name
          bucketOwnerAccountId = data.aws_caller_identity.current.account_id
        }
        aclEnabled = false
        filterConfiguration = {
          maxFileSizeInMegaBytes = "500"
        }
      })

      media_extraction_configuration = {
        image_extraction_configuration = {
          image_extraction_status = "DISABLED"
        }
        audio_extraction_configuration = null
        video_extraction_configuration = null
      }

      deletion_protection_configuration = null
      sync_schedule                     = null
    }

    s3_configuration = local.knowledge_base_type != "VECTOR" ? null : {
      bucket_arn              = "arn:aws:s3:::${var.bucket_name}"
      bucket_owner_account_id = data.aws_caller_identity.current.account_id
      inclusion_prefixes      = null
    }

    confluence_configuration  = null
    salesforce_configuration  = null
    share_point_configuration = null
    web_configuration         = null
  }

  # SMART_PARSING goes with the default MANAGED data source only.
  default_ingestion = var.data_source_configuration == null && local.knowledge_base_type == "MANAGED"

  vector_ingestion_configuration = var.vector_ingestion_configuration != null || !local.default_ingestion ? var.vector_ingestion_configuration : {
    parsing_configuration = {
      parsing_strategy                       = "SMART_PARSING"
      bedrock_data_automation_configuration  = null
      bedrock_foundation_model_configuration = null
    }

    chunking_configuration              = null
    context_enrichment_configuration    = null
    custom_transformation_configuration = null
  }
}
