terraform {
  backend "s3" {
    bucket       = "bedrock-tfstate-altsoebar0260294"
    key          = "project-bedrock/terraform.tfstate"
    region       = "us-east-1"
    use_lockfile = true
    encrypt      = true
  }
}
