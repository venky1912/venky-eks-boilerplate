{% if cookiecutter.enable_hybrid == 'yes' %}
include "root" {
  path = find_in_parent_folders()
}

terraform {
  source = "git::https://github.com/venky1912/venky-terraform-module-eks.git//modules/hybrid-node-role?ref=v0.2.1"
}

inputs = {
  cluster_name           = "{{ cookiecutter.project_slug }}-dev"
  ssm_registration_limit = 100

  tags = {
    Project     = "{{ cookiecutter.project_name }}"
    Environment = "dev"
    Owner       = "{{ cookiecutter.owner }}"
    ManagedBy   = "terragrunt"
  }
}
{% else %}
# Hybrid node role not enabled - this file is a placeholder
# Set enable_hybrid=yes to activate
{% endif %}
