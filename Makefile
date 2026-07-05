.PHONY: init plan apply destroy fmt validate clean

ENV_DIR = examples

init:
	cd $(ENV_DIR) && terraform init -backend-config=backend.hcl

plan:
	cd $(ENV_DIR) && terraform plan -var-file=terraform.tfvars

apply:
	cd $(ENV_DIR) && terraform apply -var-file=terraform.tfvars

destroy:
	cd $(ENV_DIR) && terraform destroy -var-file=terraform.tfvars

fmt:
	terraform fmt -recursive .

validate:
	terraform validate

clean:
	find . -type d -name '.terraform' -exec rm -rf {} + 2>/dev/null || true
	find . -type f -name 'terraform.tfstate*' -delete
	find . -type f -name '.terraform.lock.hcl' -delete
