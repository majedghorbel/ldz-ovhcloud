TF ?= terraform

.PHONY: init-dev plan-dev apply-dev destroy-dev \
        init-prod plan-prod apply-prod destroy-prod

init-dev:
	cd environments/dev && $(TF) init

plan-dev:
	cd environments/dev && $(TF) plan

apply-dev:
	cd environments/dev && $(TF) apply

destroy-dev:
	cd environments/dev && $(TF) destroy

init-prod:
	cd environments/prod && $(TF) init

plan-prod:
	cd environments/prod && $(TF) plan

apply-prod:
	cd environments/prod && $(TF) apply

destroy-prod:
	cd environments/prod && $(TF) destroy