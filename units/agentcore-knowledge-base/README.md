# agentcore-knowledge-base

Creates an Amazon Bedrock knowledge base from the [`agentcore/knowledge-base` module](../../modules/agentcore/knowledge-base), together with:

- One data source, which by default reads the documents in an S3 bucket.
- The IAM role that Bedrock uses to read the documents, call the embedding model and reach the vector store.

By default the knowledge base is of type `MANAGED`: Bedrock chooses the embedding model and runs the vector store. Types `VECTOR`, `KENDRA` and `SQL` are also supported.

## Usage

Add the unit to your `terragrunt.stack.hcl`:

```hcl
unit "knowledge-base" {
  source = "github.com/apapazisis/terragrunt-catalog//units/agentcore-knowledge-base"

  path = "knowledge-base"

  values = {
    name_knowledge_base = "my-kb"
    name_data_source    = "my-kb-s3"
    bucket_name         = "my-bucket"

    policy_statements = [
      {
        actions   = ["s3:ListBucket"]
        resources = ["arn:aws:s3:::my-bucket"]
      },
      {
        actions   = ["s3:GetObject"]
        resources = ["arn:aws:s3:::my-bucket/*"]
      }
    ]
  }
}
```

The bucket must already exist. Use its full name, including the suffix if it has one. To take the name from the `s3-bucket` unit instead, see [Using a bucket from the same stack](#using-a-bucket-from-the-same-stack).

The unit includes `root.hcl` from a parent folder, so your repository must have one that configures the AWS provider and the state backend.

Requires Terraform 1.9 or later and AWS provider 6.69.0 or later.

### Load the documents

Creating the knowledge base does not load any documents. Start a sync after the first apply, and again whenever the documents change:

```shell
aws bedrock-agent list-knowledge-bases
aws bedrock-agent list-data-sources --knowledge-base-id <knowledge-base-id>
aws bedrock-agent start-ingestion-job --knowledge-base-id <knowledge-base-id> --data-source-id <data-source-id>
```

## Values

| Name | Type | Default | Description |
|---|---|---|---|
| `name_knowledge_base` | `string` | required | Knowledge base name, up to 60 characters. The role is named `<name>Role` and its policy `<name>Policy`. |
| `name_data_source` | `string` | `null` | Data source name. Required, except for type `KENDRA`. |
| `bucket_name` | `string` | `null` | Bucket to read from. Required for types `MANAGED` and `VECTOR`, unless you set `data_source_configuration`, which replaces it. |
| `policy_statements` | `list(object)` | `[]` | What the role may do. See [Permissions](#permissions). |
| `knowledge_base_configuration` | `object` | type `MANAGED` | Knowledge base type and its settings. See [Knowledge base types](#knowledge-base-types). |
| `storage_configuration` | `object` | `null` | Vector store. Required for type `VECTOR`. |
| `data_source_configuration` | `object` | depends on the type | Where the documents come from. See [Data sources](#data-sources). |
| `vector_ingestion_configuration` | `object` | see [Parsing and chunking](#parsing-and-chunking) | How documents are parsed and split into chunks. |
| `data_source_description` | `string` | `null` | Data source description. |
| `data_deletion_policy` | `string` | `null` | What happens to the ingested data when the data source is deleted: `RETAIN` or `DELETE`. |
| `data_source_kms_key_arn` | `string` | `null` | KMS key that encrypts the data source. |

The four `*_configuration` values have the same structure as the blocks of the same name in the AWS provider. Look up their arguments in [`aws_bedrockagent_knowledge_base`](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/bedrockagent_knowledge_base) and [`aws_bedrockagent_data_source`](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/bedrockagent_data_source), and write each block as an object, with `=`. Blocks that can repeat, such as `seed_urls`, `filters`, `level_configuration`, `table`, `column` and `curated_query`, are lists of objects.

The unit has no outputs.

## Permissions

The role starts with no permissions, and the unit does not warn you if some are missing: the apply or the sync fails with an access error instead. Pass what the role needs in `policy_statements`. Each statement takes `actions`, `resources` and, optionally, `sid` and `effect` (default `Allow`).

| For | Actions |
|---|---|
| Documents in S3 | `s3:ListBucket` on the bucket, `s3:GetObject` on its objects |
| Your own embedding model | `bedrock:InvokeModel` on the model |
| S3 Vectors | `s3vectors:GetIndex`, `s3vectors:QueryVectors`, `s3vectors:GetVectors`, `s3vectors:PutVectors`, `s3vectors:DeleteVectors` on the index |
| OpenSearch Serverless | `aoss:APIAccessAll` on the collection |
| Aurora (RDS) | `rds:DescribeDBClusters`, `rds-data:ExecuteStatement`, `rds-data:BatchExecuteStatement` on the cluster |
| Credentials in Secrets Manager | `secretsmanager:GetSecretValue` on the secret |
| Kendra | `kendra:Retrieve`, `kendra:DescribeIndex` on the index |

For conditions, KMS and the other vector stores, see [Create a service role for Amazon Bedrock Knowledge Bases](https://docs.aws.amazon.com/bedrock/latest/userguide/kb-permissions.html). For type `SQL`, see [Set up your query engine and permissions](https://docs.aws.amazon.com/bedrock/latest/userguide/knowledge-base-prereq-structured.html).

## Knowledge base types

Set `type` in `knowledge_base_configuration`, plus only the block that belongs to it:

| `type` | Block | Also needs | Default data source |
|---|---|---|---|
| `MANAGED` | `managed_knowledge_base_configuration` | | `bucket_name`, through the managed S3 connector |
| `VECTOR` | `vector_knowledge_base_configuration` | `storage_configuration` | `bucket_name` |
| `KENDRA` | `kendra_knowledge_base_configuration` | | None |
| `SQL` | `sql_knowledge_base_configuration` | | `REDSHIFT_METADATA` |

For example, a `VECTOR` knowledge base that stores its vectors in S3 Vectors:

```hcl
values = {
  name_knowledge_base = "my-kb"
  name_data_source    = "my-kb-s3"
  bucket_name         = "my-bucket"

  knowledge_base_configuration = {
    type = "VECTOR"
    vector_knowledge_base_configuration = {
      embedding_model_arn = "arn:aws:bedrock:eu-central-1::foundation-model/amazon.titan-embed-text-v2:0"
    }
  }

  storage_configuration = {
    type = "S3_VECTORS"
    s3_vectors_configuration = {
      index_arn = "arn:aws:s3vectors:eu-central-1:123456789012:bucket/my-vectors/index/my-index"
    }
  }

  policy_statements = [
    {
      actions   = ["s3:ListBucket"]
      resources = ["arn:aws:s3:::my-bucket"]
    },
    {
      actions   = ["s3:GetObject"]
      resources = ["arn:aws:s3:::my-bucket/*"]
    },
    {
      actions   = ["bedrock:InvokeModel"]
      resources = ["arn:aws:bedrock:eu-central-1::foundation-model/amazon.titan-embed-text-v2:0"]
    },
    {
      actions = [
        "s3vectors:GetIndex",
        "s3vectors:QueryVectors",
        "s3vectors:GetVectors",
        "s3vectors:PutVectors",
        "s3vectors:DeleteVectors",
      ]
      resources = ["arn:aws:s3vectors:eu-central-1:123456789012:bucket/my-vectors/index/my-index"]
    }
  ]
}
```

The unit does not create the vector store. The index must already exist, with the same dimensions as the embedding model.

## Data sources

Set `data_source_configuration` to read from somewhere other than `bucket_name`. Which types you can use depends on the knowledge base:

- **`MANAGED`:** use `MANAGED_KNOWLEDGE_BASE_CONNECTOR` for every source, including S3 and SharePoint. The source itself goes in `connector_parameters`, as JSON.
- **Other types:** use `S3`, `WEB`, `CONFLUENCE`, `SALESFORCE`, `SHAREPOINT`, `CUSTOM` or `REDSHIFT_METADATA`. `CUSTOM` and `REDSHIFT_METADATA` have no block of their own.

For example, a `MANAGED` knowledge base that reads only bucket `my-bucket` and syncs itself every day:

```hcl
data_source_configuration = {
  type = "MANAGED_KNOWLEDGE_BASE_CONNECTOR"
  managed_knowledge_base_connector_configuration = {
    connector_parameters = jsonencode({
      type    = "S3"
      version = "1"
      connectionConfiguration = {
        bucketName           = "my-bucket"
        bucketOwnerAccountId = "123456789012"
      }
    })
    sync_schedule = {
      daily = {}
    }
  }
}
```

Or a website, for a `VECTOR` knowledge base:

```hcl
data_source_configuration = {
  type = "WEB"
  web_configuration = {
    source_configuration = {
      url_configuration = {
        seed_urls = [{ url = "https://docs.example.com" }]
      }
    }
  }
}
```

## Parsing and chunking

The default data source of a `MANAGED` knowledge base is parsed with `SMART_PARSING`. In every other case, including when you set `data_source_configuration`, the unit sets nothing and Bedrock's own defaults apply. To choose yourself, set `vector_ingestion_configuration`:

```hcl
vector_ingestion_configuration = {
  chunking_configuration = {
    chunking_strategy = "FIXED_SIZE"
    fixed_size_chunking_configuration = {
      max_tokens         = 512
      overlap_percentage = 20
    }
  }
}
```

With `NEPTUNE_ANALYTICS` storage, `context_enrichment_configuration` is required here.

## Using a bucket from the same stack

To read from a bucket that the [`s3-bucket` unit](../s3-bucket) creates, leave `bucket_name` and `policy_statements` out of `values` and set them from its outputs:

```hcl
unit "knowledge-base" {
  source = "github.com/apapazisis/terragrunt-catalog//units/agentcore-knowledge-base"

  path = "knowledge-base"

  values = {
    name_knowledge_base = "my-kb"
    name_data_source    = "my-kb-s3"
  }

  autoinclude {
    dependency "s3-bucket" {
      config_path = unit.s3-bucket.path

      mock_outputs = {
        bucket_name = "bucket-name"
        bucket_arn  = "arn:aws:s3:::bucket-name"
      }

      mock_outputs_allowed_terraform_commands = ["init", "validate", "plan"]
    }

    inputs = {
      bucket_name = dependency.s3-bucket.outputs.bucket_name

      policy_statements = [
        {
          actions   = ["s3:ListBucket"]
          resources = [dependency.s3-bucket.outputs.bucket_arn]
        },
        {
          actions   = ["s3:GetObject"]
          resources = ["${dependency.s3-bucket.outputs.bucket_arn}/*"]
        }
      ]
    }
  }
}
```

## Before you change an existing knowledge base

- **Changing the type, the embedding model or the vector store replaces the knowledge base.** Changes to `knowledge_base_configuration` or `storage_configuration` destroy it and create a new one with a new ID. Update anything that uses the old ID, and sync again.
- **Changing `name_data_source` or `vector_ingestion_configuration` replaces the data source.** Sync again afterwards.
