.ONESHELL:

CONFIG_FILE="../config/${ENV}.tfvars"
BOLD=$(shell tput bold)
YELLOW=$(shell tput setaf 3)
RESET=$(shell tput sgr0)

prep:
ifndef PROJECT_ID
	$(error PROJECT_ID is undefined. Please run `source env.sh`)
endif
ifndef TF_STATEBUCKET
	$(error TF_STATEBUCKET is undefined. Please run `source env.sh`)
endif
ifndef TF_WORKSPACENAME
	$(error TF_WORKSPACENAME is undefined. Please run `source env.sh`)
endif

	@if terraform workspace select $(TF_WORKSPACENAME); then \
		echo "\nWorkspace $(YELLOW)$(BOLD)$(TF_WORKSPACENAME)$(RESET) already initialized"; \
	else \
		echo "Initializing workspace $(YELLOW)$(BOLD)$(TF_WORKSPACENAME)$(RESET)"; \
		terraform init \
			-backend-config="bucket=$(TF_STATEBUCKET)" \
			-reconfigure; \
		terraform workspace select $(TF_WORKSPACENAME) || terraform workspace new $(TF_WORKSPACENAME); \
	fi

plan: prep
	@terraform plan \
		-lock=true \
		-var-file="$(CONFIG_FILE)"

apply: prep
	@terraform apply \
		-lock=true \
		-var-file="$(CONFIG_FILE)" \
		-auto-approve

destroy: prep
	@terraform destroy \
		-lock=true \
		-var-file="$(CONFIG_FILE)"

fmt:
	@terraform fmt \
		-check \
		-recursive

validate: prep
	@terraform validate \
		-no-color