.PHONY: init fmt validate plan apply inventory destroy
init:
	terraform init
fmt:
	terraform fmt -recursive
validate:
	terraform validate
plan:
	terraform plan -out=lab.tfplan
apply:
	terraform apply lab.tfplan
inventory:
	terraform output -raw ansible_inventory > inventory.ini
destroy:
	terraform destroy
