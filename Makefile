deploy:
	cd infra && terraform apply -auto-approve
plan:
	cd infra && terraform plan
package:
	bash scripts/package.sh
sync:
	node scripts/sync-terraform.js