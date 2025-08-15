terraform {
  backend "s3" {
    bucket                      = "${bucket}"
    key                         = "${key}"
    region                      = "${region}"
    endpoint                    = "s3.${region}.backblazeb2.com"
    access_key                  = "${access_key}"
    secret_key                  = "${secret_key}"
    skip_credentials_validation = true
    skip_metadata_api_check     = true
    skip_region_validation      = true
    force_path_style           = true
  }
}