# s3-bucket

Creates a private S3 bucket from the [`s3-bucket` module](../../modules/s3-bucket).

Every bucket gets the following, with no option to turn it off:

- All public access blocked.
- Encryption at rest: SSE-S3 (`AES256`) by default, or SSE-KMS when you set `kms_key_arn`.
- A bucket policy that denies any request not made over TLS.

## Usage

Add the unit to your `terragrunt.stack.hcl`:

```hcl
unit "s3-bucket" {
  source = "github.com/apapazisis/terragrunt-catalog//units/s3-bucket"

  path = "s3-bucket"

  values = {
    name                       = "my-bucket"
    account_regional_namespace = true
    versioning_enabled         = true
  }
}
```

The unit includes `root.hcl` from a parent folder, so your repository must have one that configures the AWS provider and the state backend.

Requires AWS provider 6.37.0 or later, the first version with `bucket_namespace` on `aws_s3_bucket`.

## Values

| Name | Type | Default | Description |
|---|---|---|---|
| `name` | `string` | required | Bucket name, or the start of it when `account_regional_namespace` is `true`. |
| `account_regional_namespace` | `bool` | `false` | Create the bucket in the account regional namespace. See [Bucket naming](#bucket-naming). |
| `force_destroy` | `bool` | `false` | Allow destroying a bucket that still contains objects. The objects are deleted permanently. |
| `kms_key_arn` | `string` | `null` | KMS key for encryption. Also turns on S3 Bucket Keys. |
| `versioning_enabled` | `bool` | `false` | Keep previous versions of objects. |

## Outputs

| Name | Description |
|---|---|
| `bucket_name` | Full bucket name, including the suffix if there is one. |
| `bucket_arn` | Bucket ARN. |

To pass them to another unit in the same stack, declare the dependency in that unit's `autoinclude` block in `terragrunt.stack.hcl`:

```hcl
unit "my-unit" {
  source = "github.com/apapazisis/terragrunt-catalog//units/my-unit"

  path = "my-unit"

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
      bucket_arn = dependency.s3-bucket.outputs.bucket_arn
    }
  }
}
```

Replace `my-unit` with the unit that needs the bucket, and `bucket_arn` under `inputs` with the variable name its module expects.

## Bucket naming

| `account_regional_namespace` | Namespace | Resulting name for `name = "my-bucket"` |
|---|---|---|
| `false` | `global` | `my-bucket` |
| `true` | `account-regional` | `my-bucket-123456789012-eu-central-1-an` |

With `false`, the name must be unique across all AWS accounts and regions, including your own. With `true`, the name is reserved to your account and region, so the same `name` works in every account and region you deploy to.

When using `true`:

- Do not end `name` with a hyphen. The module adds it.
- Keep `name` short. The full name is limited to 63 characters, which leaves 34 for `name` in `eu-central-1`.

## Before you change an existing bucket

- **Renaming replaces the bucket.** Changing `name` or `account_regional_namespace` destroys the bucket and creates a new one. Objects are not copied. If the bucket is not empty, the destroy fails unless `force_destroy` is already applied, in which case the objects are lost.
- **Do not attach a second bucket policy.** A bucket has only one policy, and this unit manages it. Another `aws_s3_bucket_policy` for the same bucket would overwrite the TLS rule.
