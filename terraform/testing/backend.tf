terraform {
  # Cloudflare R2 remote state backend
  # required env vars:
  # AWS_ACCESS_KEY_ID     - R2 token
  # AWS_SECRET_ACCESS_KEY - R2 secret
  # AWS_ENDPOINT_URL_S3   - R2 location
  backend "s3" {
    bucket       = "infra"
    key          = "testing/terraform.tfstate"
    region       = "auto"
    use_lockfile = true
    encrypt      = true

    # required for Cloudflare R2 compatibility
    skip_credentials_validation = true
    skip_metadata_api_check     = true
    skip_region_validation      = true
    skip_requesting_account_id  = true
    skip_s3_checksum            = true
    use_path_style              = true
  }
}
