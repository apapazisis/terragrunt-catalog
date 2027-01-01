variable "name_knowledge_base" {
  type = string
}

variable "name_data_source" {
  description = "Name of the data source. Required unless the type is KENDRA without data_source_configuration."
  type        = string
  default     = null

  validation {
    condition     = var.name_data_source != null || (var.knowledge_base_configuration.type == "KENDRA" && var.data_source_configuration == null)
    error_message = "name_data_source is required when the module creates a data source."
  }
}

variable "bucket_name" {
  description = "Name of the S3 bucket of the default data source. Required for types MANAGED and VECTOR, ignored when data_source_configuration is set."
  type        = string
  default     = null

  validation {
    condition     = var.bucket_name != null || var.data_source_configuration != null || !contains(["MANAGED", "VECTOR"], var.knowledge_base_configuration.type)
    error_message = "bucket_name is required for types MANAGED and VECTOR unless data_source_configuration is set."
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

variable "data_source_configuration" {
  description = <<-EOT
    Same structure as the data_source_configuration block of
    aws_bedrockagent_data_source. Set type plus only the block of that type;
    CUSTOM and REDSHIFT_METADATA have no block. By default, the data source is
    the S3 bucket bucket_name (MANAGED, VECTOR) or REDSHIFT_METADATA (SQL).
  EOT
  type = object({
    type = string

    confluence_configuration = optional(object({
      crawler_configuration = optional(object({
        filter_configuration = optional(object({
          type = string

          pattern_object_filter = optional(object({
            filters = list(object({
              exclusion_filters = optional(set(string))
              inclusion_filters = optional(set(string))
              object_type       = string
            }))
          }))
        }))
      }))

      source_configuration = optional(object({
        auth_type              = string
        credentials_secret_arn = string
        host_type              = string
        host_url               = string
      }))
    }))

    managed_knowledge_base_connector_configuration = optional(object({
      connector_parameters = optional(string)

      deletion_protection_configuration = optional(object({
        deletion_protection_status    = string
        deletion_protection_threshold = optional(number)
      }))

      media_extraction_configuration = optional(object({
        audio_extraction_configuration = optional(object({
          audio_extraction_status = string
        }))

        image_extraction_configuration = optional(object({
          image_extraction_status = string
        }))

        video_extraction_configuration = optional(object({
          video_extraction_status = string
        }))
      }))

      sync_schedule = optional(object({
        daily = optional(object({}))

        monthly = optional(object({
          day_of_month = object({
            day_number = optional(number)

            last_day_of_month = optional(object({}))
          })
        }))

        weekly = optional(object({
          day_of_week = string
        }))
      }))
    }))

    s3_configuration = optional(object({
      bucket_arn              = string
      bucket_owner_account_id = optional(string)
      inclusion_prefixes      = optional(set(string))
    }))

    salesforce_configuration = optional(object({
      crawler_configuration = optional(object({
        filter_configuration = optional(object({
          type = string

          pattern_object_filter = optional(object({
            filters = list(object({
              exclusion_filters = optional(set(string))
              inclusion_filters = optional(set(string))
              object_type       = string
            }))
          }))
        }))
      }))

      source_configuration = optional(object({
        auth_type              = string
        credentials_secret_arn = string
        host_url               = string
      }))
    }))

    share_point_configuration = optional(object({
      crawler_configuration = optional(object({
        filter_configuration = optional(object({
          type = string

          pattern_object_filter = optional(object({
            filters = list(object({
              exclusion_filters = optional(set(string))
              inclusion_filters = optional(set(string))
              object_type       = string
            }))
          }))
        }))
      }))

      source_configuration = optional(object({
        auth_type              = string
        credentials_secret_arn = string
        domain                 = string
        host_type              = string
        site_urls              = set(string)
        tenant_id              = optional(string)
      }))
    }))

    web_configuration = optional(object({
      crawler_configuration = optional(object({
        exclusion_filters = optional(set(string))
        inclusion_filters = optional(set(string))
        scope             = optional(string)
        user_agent        = optional(string)

        crawler_limits = optional(object({
          max_pages  = optional(number)
          rate_limit = optional(number)
        }))
      }))

      source_configuration = optional(object({
        url_configuration = object({
          seed_urls = optional(list(object({
            url = optional(string)
          })), [])
        })
      }))
    }))
  })
  default = null

  validation {
    condition = var.data_source_configuration == null ? true : join(",", [
      for type, config in {
        CONFLUENCE                       = var.data_source_configuration.confluence_configuration != null
        MANAGED_KNOWLEDGE_BASE_CONNECTOR = var.data_source_configuration.managed_knowledge_base_connector_configuration != null
        S3                               = var.data_source_configuration.s3_configuration != null
        SALESFORCE                       = var.data_source_configuration.salesforce_configuration != null
        SHAREPOINT                       = var.data_source_configuration.share_point_configuration != null
        WEB                              = var.data_source_configuration.web_configuration != null
      } : type if config
    ]) == (contains(["CUSTOM", "REDSHIFT_METADATA"], var.data_source_configuration.type) ? "" : var.data_source_configuration.type)
    error_message = "data_source_configuration must have a valid type and set only the block that matches it."
  }

  validation {
    condition = var.data_source_configuration == null ? true : (
      var.knowledge_base_configuration.type == "MANAGED"
      ? !contains(["S3", "WEB", "CONFLUENCE", "SALESFORCE", "SHAREPOINT"], var.data_source_configuration.type)
      : var.data_source_configuration.type != "MANAGED_KNOWLEDGE_BASE_CONNECTOR"
    )
    error_message = "A MANAGED knowledge base connects to S3, SharePoint etc. through MANAGED_KNOWLEDGE_BASE_CONNECTOR, which no other knowledge base type supports."
  }
}

variable "vector_ingestion_configuration" {
  description = <<-EOT
    How documents are parsed and chunked. Same structure as the
    vector_ingestion_configuration block of aws_bedrockagent_data_source.
    Changes replace the data source.
  EOT
  type = object({
    chunking_configuration = optional(object({
      chunking_strategy = string

      fixed_size_chunking_configuration = optional(object({
        max_tokens         = number
        overlap_percentage = number
      }))

      hierarchical_chunking_configuration = optional(object({
        overlap_tokens = number

        level_configuration = list(object({
          max_tokens = number
        }))
      }))

      semantic_chunking_configuration = optional(object({
        breakpoint_percentile_threshold = number
        buffer_size                     = number
        max_token                       = number
      }))
    }))

    context_enrichment_configuration = optional(object({
      type = string

      bedrock_foundation_model_configuration = optional(object({
        model_arn = string

        enrichment_strategy_configuration = object({
          method = string
        })
      }))
    }))

    custom_transformation_configuration = optional(object({
      intermediate_storage = object({
        s3_location = object({
          uri = string
        })
      })

      transformation = object({
        step_to_apply = string

        transformation_function = object({
          transformation_lambda_configuration = object({
            lambda_arn = string
          })
        })
      })
    }))

    parsing_configuration = optional(object({
      parsing_strategy = string

      bedrock_data_automation_configuration = optional(object({
        parsing_modality = optional(string)
      }))

      bedrock_foundation_model_configuration = optional(object({
        model_arn        = string
        parsing_modality = optional(string)

        parsing_prompt = optional(object({
          parsing_prompt_string = string
        }))
      }))
    }))
  })
  default = null

  validation {
    condition     = try(var.storage_configuration.type, null) != "NEPTUNE_ANALYTICS" || try(var.vector_ingestion_configuration.context_enrichment_configuration, null) != null
    error_message = "context_enrichment_configuration is required when the storage type is NEPTUNE_ANALYTICS."
  }
}

variable "data_source_description" {
  type    = string
  default = null
}

variable "data_deletion_policy" {
  description = "What happens to the ingested data when the data source is deleted: RETAIN or DELETE."
  type        = string
  default     = null
}

variable "data_source_kms_key_arn" {
  description = "KMS key that encrypts the data source."
  type        = string
  default     = null
}
