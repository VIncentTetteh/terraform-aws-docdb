provider "aws" {
  region = "us-east-1"
}

module "docdb" {
  source              = "../../"
  name                = "my-docdb"
  vpc_id              = "vpc-xxxxxx"
  subnet_ids          = ["subnet-abc", "subnet-def"]
  allowed_cidr_blocks = ["10.0.1.0/24"]

  master_username     = "admin"
  master_password     = "changeMe1234!" # best to use `terraform.tfvars` or SSM
  kms_key_id          = "arn:aws:kms:us-east-1:123456789012:key/abcd-1234-efgh"
  tags = {
    "Environment" = "production"
    "Owner"       = "infra-team"
  }
}
