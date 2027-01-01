resource "aws_bedrockagent_knowledge_base" "this" {
  name     = var.name_knowledge_base
  role_arn = aws_iam_role.this.arn

  knowledge_base_configuration {
    type = var.knowledge_base_configuration.type

    dynamic "kendra_knowledge_base_configuration" {
      for_each = var.knowledge_base_configuration.kendra_knowledge_base_configuration[*]

      content {
        kendra_index_arn = kendra_knowledge_base_configuration.value.kendra_index_arn
      }
    }

    dynamic "managed_knowledge_base_configuration" {
      for_each = var.knowledge_base_configuration.managed_knowledge_base_configuration[*]

      content {
        embedding_model_arn  = managed_knowledge_base_configuration.value.embedding_model_arn
        embedding_model_type = managed_knowledge_base_configuration.value.embedding_model_type

        dynamic "embedding_model_configuration" {
          for_each = managed_knowledge_base_configuration.value.embedding_model_configuration[*]

          content {
            dynamic "bedrock_embedding_model_configuration" {
              for_each = embedding_model_configuration.value.bedrock_embedding_model_configuration[*]

              content {
                dimensions          = bedrock_embedding_model_configuration.value.dimensions
                embedding_data_type = bedrock_embedding_model_configuration.value.embedding_data_type

                dynamic "audio" {
                  for_each = bedrock_embedding_model_configuration.value.audio[*]

                  content {
                    segmentation_configuration {
                      fixed_length_duration = audio.value.segmentation_configuration.fixed_length_duration
                    }
                  }
                }

                dynamic "video" {
                  for_each = bedrock_embedding_model_configuration.value.video[*]

                  content {
                    segmentation_configuration {
                      fixed_length_duration = video.value.segmentation_configuration.fixed_length_duration
                    }
                  }
                }
              }
            }
          }
        }

        dynamic "server_side_encryption_configuration" {
          for_each = managed_knowledge_base_configuration.value.server_side_encryption_configuration[*]

          content {
            kms_key_arn = server_side_encryption_configuration.value.kms_key_arn
          }
        }
      }
    }

    dynamic "sql_knowledge_base_configuration" {
      for_each = var.knowledge_base_configuration.sql_knowledge_base_configuration[*]

      content {
        type = sql_knowledge_base_configuration.value.type

        redshift_configuration {
          query_engine_configuration {
            type = sql_knowledge_base_configuration.value.redshift_configuration.query_engine_configuration.type

            dynamic "provisioned_configuration" {
              for_each = sql_knowledge_base_configuration.value.redshift_configuration.query_engine_configuration.provisioned_configuration[*]

              content {
                cluster_identifier = provisioned_configuration.value.cluster_identifier

                auth_configuration {
                  type                         = provisioned_configuration.value.auth_configuration.type
                  database_user                = provisioned_configuration.value.auth_configuration.database_user
                  username_password_secret_arn = provisioned_configuration.value.auth_configuration.username_password_secret_arn
                }
              }
            }

            dynamic "serverless_configuration" {
              for_each = sql_knowledge_base_configuration.value.redshift_configuration.query_engine_configuration.serverless_configuration[*]

              content {
                workgroup_arn = serverless_configuration.value.workgroup_arn

                auth_configuration {
                  type                         = serverless_configuration.value.auth_configuration.type
                  username_password_secret_arn = serverless_configuration.value.auth_configuration.username_password_secret_arn
                }
              }
            }
          }

          dynamic "query_generation_configuration" {
            for_each = sql_knowledge_base_configuration.value.redshift_configuration.query_generation_configuration[*]

            content {
              execution_timeout_seconds = query_generation_configuration.value.execution_timeout_seconds

              dynamic "generation_context" {
                for_each = query_generation_configuration.value.generation_context[*]

                content {
                  dynamic "curated_query" {
                    for_each = generation_context.value.curated_query

                    content {
                      natural_language = curated_query.value.natural_language
                      sql              = curated_query.value.sql
                    }
                  }

                  dynamic "table" {
                    for_each = generation_context.value.table

                    content {
                      description = table.value.description
                      inclusion   = table.value.inclusion
                      name        = table.value.name

                      dynamic "column" {
                        for_each = table.value.column

                        content {
                          description = column.value.description
                          inclusion   = column.value.inclusion
                          name        = column.value.name
                        }
                      }
                    }
                  }
                }
              }
            }
          }

          storage_configuration {
            type = sql_knowledge_base_configuration.value.redshift_configuration.storage_configuration.type

            dynamic "aws_data_catalog_configuration" {
              for_each = sql_knowledge_base_configuration.value.redshift_configuration.storage_configuration.aws_data_catalog_configuration[*]

              content {
                table_names = aws_data_catalog_configuration.value.table_names
              }
            }

            dynamic "redshift_configuration" {
              for_each = sql_knowledge_base_configuration.value.redshift_configuration.storage_configuration.redshift_configuration[*]

              content {
                database_name = redshift_configuration.value.database_name
              }
            }
          }
        }
      }
    }

    dynamic "vector_knowledge_base_configuration" {
      for_each = var.knowledge_base_configuration.vector_knowledge_base_configuration[*]

      content {
        embedding_model_arn = vector_knowledge_base_configuration.value.embedding_model_arn

        dynamic "embedding_model_configuration" {
          for_each = vector_knowledge_base_configuration.value.embedding_model_configuration[*]

          content {
            dynamic "bedrock_embedding_model_configuration" {
              for_each = embedding_model_configuration.value.bedrock_embedding_model_configuration[*]

              content {
                dimensions          = bedrock_embedding_model_configuration.value.dimensions
                embedding_data_type = bedrock_embedding_model_configuration.value.embedding_data_type

                dynamic "audio" {
                  for_each = bedrock_embedding_model_configuration.value.audio[*]

                  content {
                    segmentation_configuration {
                      fixed_length_duration = audio.value.segmentation_configuration.fixed_length_duration
                    }
                  }
                }

                dynamic "video" {
                  for_each = bedrock_embedding_model_configuration.value.video[*]

                  content {
                    segmentation_configuration {
                      fixed_length_duration = video.value.segmentation_configuration.fixed_length_duration
                    }
                  }
                }
              }
            }
          }
        }

        dynamic "supplemental_data_storage_configuration" {
          for_each = vector_knowledge_base_configuration.value.supplemental_data_storage_configuration[*]

          content {
            storage_location {
              type = supplemental_data_storage_configuration.value.storage_location.type

              s3_location {
                uri = supplemental_data_storage_configuration.value.storage_location.s3_location.uri
              }
            }
          }
        }
      }
    }
  }

  dynamic "storage_configuration" {
    for_each = var.storage_configuration[*]

    content {
      type = storage_configuration.value.type

      dynamic "mongo_db_atlas_configuration" {
        for_each = storage_configuration.value.mongo_db_atlas_configuration[*]

        content {
          collection_name        = mongo_db_atlas_configuration.value.collection_name
          credentials_secret_arn = mongo_db_atlas_configuration.value.credentials_secret_arn
          database_name          = mongo_db_atlas_configuration.value.database_name
          endpoint               = mongo_db_atlas_configuration.value.endpoint
          endpoint_service_name  = mongo_db_atlas_configuration.value.endpoint_service_name
          text_index_name        = mongo_db_atlas_configuration.value.text_index_name
          vector_index_name      = mongo_db_atlas_configuration.value.vector_index_name

          field_mapping {
            metadata_field = mongo_db_atlas_configuration.value.field_mapping.metadata_field
            text_field     = mongo_db_atlas_configuration.value.field_mapping.text_field
            vector_field   = mongo_db_atlas_configuration.value.field_mapping.vector_field
          }
        }
      }

      dynamic "neptune_analytics_configuration" {
        for_each = storage_configuration.value.neptune_analytics_configuration[*]

        content {
          graph_arn = neptune_analytics_configuration.value.graph_arn

          field_mapping {
            metadata_field = neptune_analytics_configuration.value.field_mapping.metadata_field
            text_field     = neptune_analytics_configuration.value.field_mapping.text_field
          }
        }
      }

      dynamic "opensearch_managed_cluster_configuration" {
        for_each = storage_configuration.value.opensearch_managed_cluster_configuration[*]

        content {
          domain_arn        = opensearch_managed_cluster_configuration.value.domain_arn
          domain_endpoint   = opensearch_managed_cluster_configuration.value.domain_endpoint
          vector_index_name = opensearch_managed_cluster_configuration.value.vector_index_name

          field_mapping {
            metadata_field = opensearch_managed_cluster_configuration.value.field_mapping.metadata_field
            text_field     = opensearch_managed_cluster_configuration.value.field_mapping.text_field
            vector_field   = opensearch_managed_cluster_configuration.value.field_mapping.vector_field
          }
        }
      }

      dynamic "opensearch_serverless_configuration" {
        for_each = storage_configuration.value.opensearch_serverless_configuration[*]

        content {
          collection_arn    = opensearch_serverless_configuration.value.collection_arn
          vector_index_name = opensearch_serverless_configuration.value.vector_index_name

          field_mapping {
            metadata_field = opensearch_serverless_configuration.value.field_mapping.metadata_field
            text_field     = opensearch_serverless_configuration.value.field_mapping.text_field
            vector_field   = opensearch_serverless_configuration.value.field_mapping.vector_field
          }
        }
      }

      dynamic "pinecone_configuration" {
        for_each = storage_configuration.value.pinecone_configuration[*]

        content {
          connection_string      = pinecone_configuration.value.connection_string
          credentials_secret_arn = pinecone_configuration.value.credentials_secret_arn
          namespace              = pinecone_configuration.value.namespace

          field_mapping {
            metadata_field = pinecone_configuration.value.field_mapping.metadata_field
            text_field     = pinecone_configuration.value.field_mapping.text_field
          }
        }
      }

      dynamic "rds_configuration" {
        for_each = storage_configuration.value.rds_configuration[*]

        content {
          credentials_secret_arn = rds_configuration.value.credentials_secret_arn
          database_name          = rds_configuration.value.database_name
          resource_arn           = rds_configuration.value.resource_arn
          table_name             = rds_configuration.value.table_name

          field_mapping {
            custom_metadata_field = rds_configuration.value.field_mapping.custom_metadata_field
            metadata_field        = rds_configuration.value.field_mapping.metadata_field
            primary_key_field     = rds_configuration.value.field_mapping.primary_key_field
            text_field            = rds_configuration.value.field_mapping.text_field
            vector_field          = rds_configuration.value.field_mapping.vector_field
          }
        }
      }

      dynamic "redis_enterprise_cloud_configuration" {
        for_each = storage_configuration.value.redis_enterprise_cloud_configuration[*]

        content {
          credentials_secret_arn = redis_enterprise_cloud_configuration.value.credentials_secret_arn
          endpoint               = redis_enterprise_cloud_configuration.value.endpoint
          vector_index_name      = redis_enterprise_cloud_configuration.value.vector_index_name

          field_mapping {
            metadata_field = redis_enterprise_cloud_configuration.value.field_mapping.metadata_field
            text_field     = redis_enterprise_cloud_configuration.value.field_mapping.text_field
            vector_field   = redis_enterprise_cloud_configuration.value.field_mapping.vector_field
          }
        }
      }

      dynamic "s3_vectors_configuration" {
        for_each = storage_configuration.value.s3_vectors_configuration[*]

        content {
          index_arn         = s3_vectors_configuration.value.index_arn
          index_name        = s3_vectors_configuration.value.index_name
          vector_bucket_arn = s3_vectors_configuration.value.vector_bucket_arn
        }
      }
    }
  }

  depends_on = [aws_iam_role_policy.this]
}

resource "aws_bedrockagent_data_source" "this" {
  count = local.data_source_type != null ? 1 : 0

  name              = var.name_data_source
  knowledge_base_id = aws_bedrockagent_knowledge_base.this.id

  data_source_configuration {
    type = local.data_source_type

    dynamic "managed_knowledge_base_connector_configuration" {
      for_each = local.knowledge_base_type == "MANAGED" ? [1] : []

      content {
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

        media_extraction_configuration {
          image_extraction_configuration {
            image_extraction_status = "DISABLED"
          }
        }
      }
    }

    dynamic "s3_configuration" {
      for_each = local.knowledge_base_type == "VECTOR" ? [1] : []

      content {
        bucket_arn              = "arn:aws:s3:::${var.bucket_name}"
        bucket_owner_account_id = data.aws_caller_identity.current.account_id
      }
    }
  }

  dynamic "vector_ingestion_configuration" {
    for_each = local.knowledge_base_type == "MANAGED" ? [1] : []

    content {
      parsing_configuration {
        parsing_strategy = "SMART_PARSING"
      }
    }
  }
}
