# Reads outputs from the infra boilerplate's remote state
# This allows EKS boilerplate to consume VPC, IAM, Security outputs

include "root" {
  path = find_in_parent_folders()
}

terraform {
  source = "${get_parent_terragrunt_dir()}/modules/infra-remote-state"
}

inputs = {
  infra_state_bucket = "{{ cookiecutter.infra_state_bucket_dev }}"
  infra_state_region = "{{ cookiecutter.infra_state_region }}"
}
