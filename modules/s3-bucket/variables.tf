variable "name" {
  type = string
}

variable "force_destroy" {
  type    = bool
  default = false
}

variable "kms_key_arn" {
  type    = string
  default = null
}

variable "versioning_enabled" {
  type    = bool
  default = false
}