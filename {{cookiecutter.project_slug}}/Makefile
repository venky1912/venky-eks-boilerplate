.PHONY: deploy plan destroy kubeconfig

ENV ?= dev

deploy:
	@echo "=== Deploying EKS ($(ENV)) ==="
	cd environments/$(ENV)/cluster && terragrunt apply --terragrunt-non-interactive
	cd environments/$(ENV)/addons && terragrunt apply --terragrunt-non-interactive
	cd environments/$(ENV)/node-groups && terragrunt apply --terragrunt-non-interactive
	cd environments/$(ENV)/karpenter && terragrunt apply --terragrunt-non-interactive

plan:
	cd environments/$(ENV) && terragrunt run-all plan --terragrunt-non-interactive

destroy:
	cd environments/$(ENV)/karpenter && terragrunt destroy --terragrunt-non-interactive || true
	cd environments/$(ENV)/node-groups && terragrunt destroy --terragrunt-non-interactive || true
	cd environments/$(ENV)/addons && terragrunt destroy --terragrunt-non-interactive || true
	cd environments/$(ENV)/cluster && terragrunt destroy --terragrunt-non-interactive

kubeconfig:
	aws eks update-kubeconfig --region {{ cookiecutter.aws_region }} --name {{ cookiecutter.project_slug }}-$(ENV)

fmt:
	terraform fmt -recursive modules/
