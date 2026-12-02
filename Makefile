TF ?= terraform

.PHONY: init-iam plan-iam apply-iam init-network plan-network apply-network \
        init-dev plan-dev apply-dev destroy-dev init-prd plan-prd apply-prd destroy-prd

init-iam:
	cd environments/shared-iam && $(TF) init

plan-iam:
	cd environments/shared-iam && $(TF) plan

apply-iam:
	cd environments/shared-iam && $(TF) apply

init-network:
	cd environments/shared-network && $(TF) init

plan-network:
	cd environments/shared-network && $(TF) plan

apply-network:
	cd environments/shared-network && $(TF) apply

init-dev:
	cd environments/dev && $(TF) init

plan-dev:
	cd environments/dev && $(TF) plan

apply-dev:
	cd environments/dev && $(TF) apply

destroy-dev:
	cd environments/dev && $(TF) destroy

init-prd:
	cd environments/prd && $(TF) init

plan-prd:
	cd environments/prd && $(TF) plan

apply-prd:
	cd environments/prd && $(TF) apply

destroy-prd:
	cd environments/prd && $(TF) destroy