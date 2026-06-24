locals {
  shared = read_terragrunt_config("${get_parent_terragrunt_dir()}/shared.hcl")
  env    = read_terragrunt_config(find_in_parent_folders("env.hcl"))
  region = local.shared.locals.region
  project = local.shared.locals.project
  environment = local.env.locals.environment
}

generate "provider" {
  path      = "provider.tf"
  if_exists = "overwrite_terragrunt"
  contents  = <<-EOF
    provider "aws" {
      region = "${local.region}"
    }
  EOF
}

remote_state {
  backend = "s3"
  config = {
    bucket         = "${local.project}-eks-tfstate-${local.environment}"
    key            = "${path_relative_to_include()}/terraform.tfstate"
    region         = local.region
    encrypt        = true
    dynamodb_table = "${local.project}-eks-tflock-${local.environment}"
  }
  generate = {
    path      = "backend.tf"
    if_exists = "overwrite_terragrunt"
  }
}
