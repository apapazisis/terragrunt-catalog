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
  count = local.data_source_configuration.type != null ? 1 : 0

  name                 = var.name_data_source
  description          = var.data_source_description
  knowledge_base_id    = aws_bedrockagent_knowledge_base.this.id
  data_deletion_policy = var.data_deletion_policy

  data_source_configuration {
    type = local.data_source_configuration.type

    dynamic "confluence_configuration" {
      for_each = local.data_source_configuration.confluence_configuration[*]

      content {
        dynamic "crawler_configuration" {
          for_each = confluence_configuration.value.crawler_configuration[*]

          content {
            dynamic "filter_configuration" {
              for_each = crawler_configuration.value.filter_configuration[*]

              content {
                type = filter_configuration.value.type

                dynamic "pattern_object_filter" {
                  for_each = filter_configuration.value.pattern_object_filter[*]

                  content {
                    dynamic "filters" {
                      for_each = pattern_object_filter.value.filters

                      content {
                        exclusion_filters = filters.value.exclusion_filters
                        inclusion_filters = filters.value.inclusion_filters
                        object_type       = filters.value.object_type
                      }
                    }
                  }
                }
              }
            }
          }
        }

        dynamic "source_configuration" {
          for_each = confluence_configuration.value.source_configuration[*]

          content {
            auth_type              = source_configuration.value.auth_type
            credentials_secret_arn = source_configuration.value.credentials_secret_arn
            host_type              = source_configuration.value.host_type
            host_url               = source_configuration.value.host_url
          }
        }
      }
    }

    dynamic "managed_knowledge_base_connector_configuration" {
      for_each = local.data_source_configuration.managed_knowledge_base_connector_configuration[*]

      content {
        connector_parameters = managed_knowledge_base_connector_configuration.value.connector_parameters

        dynamic "deletion_protection_configuration" {
          for_each = managed_knowledge_base_connector_configuration.value.deletion_protection_configuration[*]

          content {
            deletion_protection_status    = deletion_protection_configuration.value.deletion_protection_status
            deletion_protection_threshold = deletion_protection_configuration.value.deletion_protection_threshold
          }
        }

        dynamic "media_extraction_configuration" {
          for_each = managed_knowledge_base_connector_configuration.value.media_extraction_configuration[*]

          content {
            dynamic "audio_extraction_configuration" {
              for_each = media_extraction_configuration.value.audio_extraction_configuration[*]

              content {
                audio_extraction_status = audio_extraction_configuration.value.audio_extraction_status
              }
            }

            dynamic "image_extraction_configuration" {
              for_each = media_extraction_configuration.value.image_extraction_configuration[*]

              content {
                image_extraction_status = image_extraction_configuration.value.image_extraction_status
              }
            }

            dynamic "video_extraction_configuration" {
              for_each = media_extraction_configuration.value.video_extraction_configuration[*]

              content {
                video_extraction_status = video_extraction_configuration.value.video_extraction_status
              }
            }
          }
        }

        dynamic "sync_schedule" {
          for_each = managed_knowledge_base_connector_configuration.value.sync_schedule[*]

          content {
            dynamic "daily" {
              for_each = sync_schedule.value.daily[*]

              content {}
            }

            dynamic "monthly" {
              for_each = sync_schedule.value.monthly[*]

              content {
                day_of_month {
                  day_number = monthly.value.day_of_month.day_number

                  dynamic "last_day_of_month" {
                    for_each = monthly.value.day_of_month.last_day_of_month[*]

                    content {}
                  }
                }
              }
            }

            dynamic "weekly" {
              for_each = sync_schedule.value.weekly[*]

              content {
                day_of_week = weekly.value.day_of_week
              }
            }
          }
        }
      }
    }

    dynamic "s3_configuration" {
      for_each = local.data_source_configuration.s3_configuration[*]

      content {
        bucket_arn              = s3_configuration.value.bucket_arn
        bucket_owner_account_id = s3_configuration.value.bucket_owner_account_id
        inclusion_prefixes      = s3_configuration.value.inclusion_prefixes
      }
    }

    dynamic "salesforce_configuration" {
      for_each = local.data_source_configuration.salesforce_configuration[*]

      content {
        dynamic "crawler_configuration" {
          for_each = salesforce_configuration.value.crawler_configuration[*]

          content {
            dynamic "filter_configuration" {
              for_each = crawler_configuration.value.filter_configuration[*]

              content {
                type = filter_configuration.value.type

                dynamic "pattern_object_filter" {
                  for_each = filter_configuration.value.pattern_object_filter[*]

                  content {
                    dynamic "filters" {
                      for_each = pattern_object_filter.value.filters

                      content {
                        exclusion_filters = filters.value.exclusion_filters
                        inclusion_filters = filters.value.inclusion_filters
                        object_type       = filters.value.object_type
                      }
                    }
                  }
                }
              }
            }
          }
        }

        dynamic "source_configuration" {
          for_each = salesforce_configuration.value.source_configuration[*]

          content {
            auth_type              = source_configuration.value.auth_type
            credentials_secret_arn = source_configuration.value.credentials_secret_arn
            host_url               = source_configuration.value.host_url
          }
        }
      }
    }

    dynamic "share_point_configuration" {
      for_each = local.data_source_configuration.share_point_configuration[*]

      content {
        dynamic "crawler_configuration" {
          for_each = share_point_configuration.value.crawler_configuration[*]

          content {
            dynamic "filter_configuration" {
              for_each = crawler_configuration.value.filter_configuration[*]

              content {
                type = filter_configuration.value.type

                dynamic "pattern_object_filter" {
                  for_each = filter_configuration.value.pattern_object_filter[*]

                  content {
                    dynamic "filters" {
                      for_each = pattern_object_filter.value.filters

                      content {
                        exclusion_filters = filters.value.exclusion_filters
                        inclusion_filters = filters.value.inclusion_filters
                        object_type       = filters.value.object_type
                      }
                    }
                  }
                }
              }
            }
          }
        }

        dynamic "source_configuration" {
          for_each = share_point_configuration.value.source_configuration[*]

          content {
            auth_type              = source_configuration.value.auth_type
            credentials_secret_arn = source_configuration.value.credentials_secret_arn
            domain                 = source_configuration.value.domain
            host_type              = source_configuration.value.host_type
            site_urls              = source_configuration.value.site_urls
            tenant_id              = source_configuration.value.tenant_id
          }
        }
      }
    }

    dynamic "web_configuration" {
      for_each = local.data_source_configuration.web_configuration[*]

      content {
        dynamic "crawler_configuration" {
          for_each = web_configuration.value.crawler_configuration[*]

          content {
            exclusion_filters = crawler_configuration.value.exclusion_filters
            inclusion_filters = crawler_configuration.value.inclusion_filters
            scope             = crawler_configuration.value.scope
            user_agent        = crawler_configuration.value.user_agent

            dynamic "crawler_limits" {
              for_each = crawler_configuration.value.crawler_limits[*]

              content {
                max_pages  = crawler_limits.value.max_pages
                rate_limit = crawler_limits.value.rate_limit
              }
            }
          }
        }

        dynamic "source_configuration" {
          for_each = web_configuration.value.source_configuration[*]

          content {
            url_configuration {
              dynamic "seed_urls" {
                for_each = source_configuration.value.url_configuration.seed_urls

                content {
                  url = seed_urls.value.url
                }
              }
            }
          }
        }
      }
    }
  }

  dynamic "server_side_encryption_configuration" {
    for_each = var.data_source_kms_key_arn[*]

    content {
      kms_key_arn = server_side_encryption_configuration.value
    }
  }

  dynamic "vector_ingestion_configuration" {
    for_each = local.vector_ingestion_configuration[*]

    content {
      dynamic "chunking_configuration" {
        for_each = vector_ingestion_configuration.value.chunking_configuration[*]

        content {
          chunking_strategy = chunking_configuration.value.chunking_strategy

          dynamic "fixed_size_chunking_configuration" {
            for_each = chunking_configuration.value.fixed_size_chunking_configuration[*]

            content {
              max_tokens         = fixed_size_chunking_configuration.value.max_tokens
              overlap_percentage = fixed_size_chunking_configuration.value.overlap_percentage
            }
          }

          dynamic "hierarchical_chunking_configuration" {
            for_each = chunking_configuration.value.hierarchical_chunking_configuration[*]

            content {
              overlap_tokens = hierarchical_chunking_configuration.value.overlap_tokens

              dynamic "level_configuration" {
                for_each = hierarchical_chunking_configuration.value.level_configuration

                content {
                  max_tokens = level_configuration.value.max_tokens
                }
              }
            }
          }

          dynamic "semantic_chunking_configuration" {
            for_each = chunking_configuration.value.semantic_chunking_configuration[*]

            content {
              breakpoint_percentile_threshold = semantic_chunking_configuration.value.breakpoint_percentile_threshold
              buffer_size                     = semantic_chunking_configuration.value.buffer_size
              max_token                       = semantic_chunking_configuration.value.max_token
            }
          }
        }
      }

      dynamic "context_enrichment_configuration" {
        for_each = vector_ingestion_configuration.value.context_enrichment_configuration[*]

        content {
          type = context_enrichment_configuration.value.type

          dynamic "bedrock_foundation_model_configuration" {
            for_each = context_enrichment_configuration.value.bedrock_foundation_model_configuration[*]

            content {
              model_arn = bedrock_foundation_model_configuration.value.model_arn

              enrichment_strategy_configuration {
                method = bedrock_foundation_model_configuration.value.enrichment_strategy_configuration.method
              }
            }
          }
        }
      }

      dynamic "custom_transformation_configuration" {
        for_each = vector_ingestion_configuration.value.custom_transformation_configuration[*]

        content {
          intermediate_storage {
            s3_location {
              uri = custom_transformation_configuration.value.intermediate_storage.s3_location.uri
            }
          }

          transformation {
            step_to_apply = custom_transformation_configuration.value.transformation.step_to_apply

            transformation_function {
              transformation_lambda_configuration {
                lambda_arn = custom_transformation_configuration.value.transformation.transformation_function.transformation_lambda_configuration.lambda_arn
              }
            }
          }
        }
      }

      dynamic "parsing_configuration" {
        for_each = vector_ingestion_configuration.value.parsing_configuration[*]

        content {
          parsing_strategy = parsing_configuration.value.parsing_strategy

          dynamic "bedrock_data_automation_configuration" {
            for_each = parsing_configuration.value.bedrock_data_automation_configuration[*]

            content {
              parsing_modality = bedrock_data_automation_configuration.value.parsing_modality
            }
          }

          dynamic "bedrock_foundation_model_configuration" {
            for_each = parsing_configuration.value.bedrock_foundation_model_configuration[*]

            content {
              model_arn        = bedrock_foundation_model_configuration.value.model_arn
              parsing_modality = bedrock_foundation_model_configuration.value.parsing_modality

              dynamic "parsing_prompt" {
                for_each = bedrock_foundation_model_configuration.value.parsing_prompt[*]

                content {
                  parsing_prompt_string = parsing_prompt.value.parsing_prompt_string
                }
              }
            }
          }
        }
      }
    }
  }
}
