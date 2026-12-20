SHELL := /bin/bash
.SHELLFLAGS := -ec
TF := terraform -chdir=terraform

.PHONY: init plan apply inventory deploy check destroy

init:
	$(TF) init
	ansible-galaxy collection install -r ansible/requirements.yml

plan:
	$(TF) fmt -check
	$(TF) validate
	$(TF) plan

apply:
	@umask 077 && $(TF) apply

inventory:
	@set -e; ip=$$($(TF) output -raw vm_public_ip); domain=$$($(TF) output -raw domain); \
	[[ "$$ip" =~ ^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$$ && "$$domain" =~ ^[a-z0-9.-]+$$ ]] || exit 1; \
	printf '[nextcloud]\n%s nc_domain=%s\n' "$$ip" "$$domain" > ansible/inventory.ini

deploy: inventory
	@: "$${NC_DB_PASSWORD:?Задайте NC_DB_PASSWORD}" "$${NC_ADMIN_PASSWORD:?Задайте NC_ADMIN_PASSWORD}"
	cd ansible && ansible-playbook playbook.yml

check: inventory
	bash scripts/check.sh
	cd ansible && ansible-playbook verify.yml

destroy:
	@umask 077 && $(TF) destroy
	@$(RM) ansible/inventory.ini
