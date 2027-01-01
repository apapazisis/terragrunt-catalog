variable "name_knowledge_base" {
  type = string
}

variable "name_data_source" {
  description = "Name of the data source. Required for every type except KENDRA, which has none."
  type        = string
  default     = null

  validation {
    condition     = var.knowledge_base_configuration.type == "KENDRA" || var.name_data_source != null
    error_message = "name_data_source is required unless the knowledge base type is KENDRA."
  }
}

variable "bucket_name" {
  description = "Name of the S3 bucket the knowledge base reads from. Required for types MANAGED and VECTOR."
  type        = string
  default     = null

  validation {
    condition     = !contains(["MANAGED", "VECTOR"], var.knowledge_base_configuration.type) || var.bucket_name != null
    error_message = "bucket_name is required when the knowledge base type is MANAGED or VECTOR."
  }
}

variable "policy_statements" {
  description = "IAM policy statements of the knowledge base role, e.g. read access to the S3 bucket."
  type = list(object({
    sid       = optional(string)
    effect    = optional(string, "Allow")
    actions   = list(string)
    resources = list(string)
  }))
  default = []
}

variable "knowledge_base_configuration" {
  description = <<-EOT
    Same structure as the knowledge_base_configuration block of
    aws_bedrockagent_knowledge_base. Set type to MANAGED, VECTOR, KENDRA or SQL,
    plus only the block of that type. Changes replace the knowledge base.
  EOT
  type = object({
    type = string

    kendra_knowledge_base_configuration = optional(object({
      kendra_index_arn = string
    }))

    managed_knowledge_base_configuration = optional(object({
      embedding_model_arn  = optional(string)
      embedding_model_type = optional(string, "MANAGED")

      embedding_model_configuration = optional(object({
        bedrock_embedding_model_configuration = optional(object({
          dimensions          = optional(number)
          embedding_data_type = optional(string)

          audio = optional(object({
            segmentation_configuration = object({
              fixed_length_duration = number
            })
          }))

          video = optional(object({
            segmentation_configuration = object({
              fixed_length_duration = number
            })
          }))
        }))
      }))

      server_side_encryption_configuration = optional(object({
        kms_key_arn = optional(string)
      }))
    }))

    sql_knowledge_base_configuration = optional(object({
      type = string

      redshift_configuration = object({
        query_engine_configuration = object({
          type = string

          provisioned_configuration = optional(object({
            cluster_identifier = string

            auth_configuration = object({
              type                         = string
              database_user                = optional(string)
              username_password_secret_arn = optional(string)
            })
          }))

          serverless_configuration = optional(object({
            workgroup_arn = string

            auth_configuration = object({
              type                         = string
              username_password_secret_arn = optional(string)
            })
          }))
        })

        query_generation_configuration = optional(object({
          execution_timeout_seconds = optional(number)

          generation_context = optional(object({
            curated_query = optional(list(object({
              natural_language = string
              sql              = string
            })), [])

            table = optional(list(object({
              description = optional(string)
              inclusion   = optional(string)
              name        = string

              column = optional(list(object({
                description = optional(string)
                inclusion   = optional(string)
                name        = optional(string)
              })), [])
            })), [])
          }))
        }))

        storage_configuration = object({
          type = string

          aws_data_catalog_configuration = optional(object({
            table_names = set(string)
          }))

          redshift_configuration = optional(object({
            database_name = string
          }))
        })
      })
    }))

    vector_knowledge_base_configuration = optional(object({
      embedding_model_arn = string

      embedding_model_configuration = optional(object({
        bedrock_embedding_model_configuration = optional(object({
          dimensions          = optional(number)
          embedding_data_type = optional(string)

          audio = optional(object({
            segmentation_configuration = object({
              fixed_length_duration = number
            })
          }))

          video = optional(object({
            segmentation_configuration = object({
              fixed_length_duration = number
            })
          }))
        }))
      }))

      supplemental_data_storage_configuration = optional(object({
        storage_location = object({
          type = string

          s3_location = object({
            uri = string
          })
        })
      }))
    }))
  })
  default = {
    type                                 = "MANAGED"
    managed_knowledge_base_configuration = {}
  }
  nullable = false

  validation {
    condition = join(",", [
      for type, config in {
        KENDRA  = var.knowledge_base_configuration.kendra_knowledge_base_configuration != null
        MANAGED = var.knowledge_base_configuration.managed_knowledge_base_configuration != null
        SQL     = var.knowledge_base_configuration.sql_knowledge_base_configuration != null
        VECTOR  = var.knowledge_base_configuration.vector_knowledge_base_configuration != null
      } : type if config
    ]) == var.knowledge_base_configuration.type
    error_message = "type must be MANAGED, VECTOR, KENDRA or SQL, and only the matching <type>_knowledge_base_configuration must be set."
  }

  validation {
    condition = try(var.knowledge_base_configuration.managed_knowledge_base_configuration.embedding_model_type, null) != "CUSTOM" || try(
      var.knowledge_base_configuration.managed_knowledge_base_configuration.embedding_model_arn != null &&
      var.knowledge_base_configuration.managed_knowledge_base_configuration.embedding_model_configuration != null,
      false
    )
    error_message = "embedding_model_arn and embedding_model_configuration are required when embedding_model_type is CUSTOM."
  }
}

variable "storage_configuration" {
  description = <<-EOT
    Vector store of the knowledge base. Same structure as the storage_configuration
    block of aws_bedrockagent_knowledge_base. Required for type VECTOR.
  EOT
  type = object({
    type = string

    mongo_db_atlas_configuration = optional(object({
      collection_name        = string
      credentials_secret_arn = string
      database_name          = string
      endpoint               = string
      endpoint_service_name  = optional(string)
      text_index_name        = optional(string)
      vector_index_name      = string

      field_mapping = object({
        metadata_field = string
        text_field     = string
        vector_field   = string
      })
    }))

    neptune_analytics_configuration = optional(object({
      graph_arn = string

      field_mapping = object({
        metadata_field = string
        text_field     = string
      })
    }))

    opensearch_managed_cluster_configuration = optional(object({
      domain_arn        = string
      domain_endpoint   = string
      vector_index_name = string

      field_mapping = object({
        metadata_field = string
        text_field     = string
        vector_field   = string
      })
    }))

    opensearch_serverless_configuration = optional(object({
      collection_arn    = string
      vector_index_name = string

      field_mapping = object({
        metadata_field = string
        text_field     = string
        vector_field   = string
      })
    }))

    pinecone_configuration = optional(object({
      connection_string      = string
      credentials_secret_arn = string
      namespace              = optional(string)

      field_mapping = object({
        metadata_field = string
        text_field     = string
      })
    }))

    rds_configuration = optional(object({
      credentials_secret_arn = string
      database_name          = string
      resource_arn           = string
      table_name             = string

      field_mapping = object({
        custom_metadata_field = optional(string)
        metadata_field        = string
        primary_key_field     = string
        text_field            = string
        vector_field          = string
      })
    }))

    redis_enterprise_cloud_configuration = optional(object({
      credentials_secret_arn = string
      endpoint               = string
      vector_index_name      = string

      field_mapping = object({
        metadata_field = optional(string)
        text_field     = optional(string)
        vector_field   = optional(string)
      })
    }))

    s3_vectors_configuration = optional(object({
      index_arn         = optional(string)
      index_name        = optional(string)
      vector_bucket_arn = optional(string)
    }))
  })
  default = null

  validation {
    condition     = var.knowledge_base_configuration.type != "VECTOR" || var.storage_configuration != null
    error_message = "storage_configuration is required when the knowledge base type is VECTOR."
  }

  validation {
    condition = var.storage_configuration == null ? true : join(",", [
      for type, config in {
        MONGO_DB_ATLAS             = var.storage_configuration.mongo_db_atlas_configuration != null
        NEPTUNE_ANALYTICS          = var.storage_configuration.neptune_analytics_configuration != null
        OPENSEARCH_MANAGED_CLUSTER = var.storage_configuration.opensearch_managed_cluster_configuration != null
        OPENSEARCH_SERVERLESS      = var.storage_configuration.opensearch_serverless_configuration != null
        PINECONE                   = var.storage_configuration.pinecone_configuration != null
        RDS                        = var.storage_configuration.rds_configuration != null
        REDIS_ENTERPRISE_CLOUD     = var.storage_configuration.redis_enterprise_cloud_configuration != null
        S3_VECTORS                 = var.storage_configuration.s3_vectors_configuration != null
      } : type if config
    ]) == var.storage_configuration.type
    error_message = "storage_configuration must set only the block that matches its type."
  }
}
