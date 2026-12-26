terraform {
  backend "s3" {
    bucket       = "opsnest-tfstate-758117888127"
    key          = "opsnest/terraform.tfstate"
    region       = "eu-north-1"
    encrypt      = true
    use_lockfile = true
  }
}
