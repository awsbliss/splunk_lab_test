terraform {
  required_version = ">= 1.10.0"

  backend "s3" {
    bucket       = "splunk-tf-state-testlab-2026"
    key          = "splunk/prod/terraform.tfstate"
    region       = "ap-southeast-2"
    encrypt      = true
    use_lockfile = true
  }
}
