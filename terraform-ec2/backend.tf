terraform {
  backend "s3" {
    bucket       = "bittu-terraform-state-627004038243"
    key          = "terraform/ec2/terraform.tfstate"
    region       = "ap-south-1"
    encrypt      = true
    use_lockfile = true
  }
}
