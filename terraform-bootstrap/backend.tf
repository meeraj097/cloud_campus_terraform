terraform {
  backend "s3" {
    bucket       = "tf-state-541227054167-01"
    key          = "bootstrap/terraform.tfstate"
    region       = "us-west-2"
    use_lockfile = true
  }
}

