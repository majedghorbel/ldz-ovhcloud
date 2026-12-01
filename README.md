# OVHcloud SiteInstitutionnel Landing Zone

Infrastructure as Code bootstrap for the **SiteInstitutionnel** OVHcloud environment using **Terraform or OpenTofu**.

This repository bootstraps the initial OVHcloud landing zone:

- OVHcloud vRack
- Public Cloud project for development
- Public Cloud project for production
- vRack ↔ Public Cloud project association
- OVHcloud IAM group
- OVHcloud IAM user
- Public Cloud administrative IAM policy
- Separate Terraform state per environment
- Environment-specific configuration
- Reusable Terraform/OpenTofu modules

The infrastructure is designed to evolve toward a complete landing zone including private networking, Kubernetes, databases, gateways, container registry, DNS, monitoring, and CI/CD.

---

## 1. Architecture

The initial target architecture is:

```text
                                    OVHcloud Account
                                          │
                    ┌─────────────────────┴─────────────────────┐
                    │                                           │
                    │                 IAM                       │
                    │                                           │
                    │        npsiovh_DevOps_Groupe              │
                    │                  │                        │
                    │                  └── mounaim               │
                    │                                           │
                    │              Public Cloud Admin            │
                    │                 IAM Policy                 │
                    │                                           │
                    └─────────────────────┬─────────────────────┘
                                          │
                                          │
                                  SiteInstitutionnel
                                      vRack
                                   pn-XXXXXXXX
                                          │
                         ┌────────────────┴────────────────┐
                         │                                 │
                         │                                 │
                SiteInstitutionnel Dev              SiteInstitutionnel Prd
                  Public Cloud Project               Public Cloud Project
                         │                                 │
                         │                                 │
                    DEV networks                       PROD networks
                         │                                 │
                    Applications                       Applications
```

The vRack is intended to provide shared private connectivity between the environments while the Public Cloud projects remain separated.

---

# 2. Environments

The repository contains two logical environments:

```text
environments/
├── dev/
└── prod/
```

## Development

```text
SiteInstitutionnel Dev
```

Development is intended for:

- development workloads
- testing
- integration
- CI/CD validation
- non-production infrastructure

## Production / Prd

The requested production environment is currently named:

```text
SiteInstitutionnel Prd
```

---

# 3. Repository structure

```text
ovh-siteinstitutionnel/
│
├── README.md
├── .gitignore
├── Makefile
│
├── bootstrap/
│   └── README.md
│
├── environments/
│   │
│   ├── dev/
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   ├── terraform.tfvars.example
│   │   └── outputs.tf
│   │
│   └── prod/
│       ├── main.tf
│       ├── variables.tf
│       ├── terraform.tfvars.example
│       └── outputs.tf
│
├── modules/
│   │
│   ├── ovh-project/
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   │
│   └── iam/
│       ├── main.tf
│       ├── variables.tf
│       └── outputs.tf
│
└── scripts/
    ├── init.sh
    └── generate-password.sh
```

---

# 4. Prerequisites

Before running the bootstrap, ensure the following are available.

## Required

- OVHcloud account
- OVHcloud Public Cloud access
- OVHcloud API credentials
- Terraform >= 1.6 or compatible OpenTofu version
- Git
- Bash
- OpenSSL

## OVHcloud API credentials

You already have:

```text
application_key
application_secret
consumer_key
```

These are used by Terraform/OpenTofu to authenticate against the OVHcloud API.

Do not commit these credentials to Git.

---

# 5. OVHcloud API authentication

Set the credentials as environment variables.

Example:

```bash
export OVH_ENDPOINT="ovh-eu"
export OVH_APPLICATION_KEY="XXXXXXXXXXXXXXXX"
export OVH_APPLICATION_SECRET="XXXXXXXXXXXXXXXX"
export OVH_CONSUMER_KEY="XXXXXXXXXXXXXXXX"
```

For the French OVHcloud API endpoint:

```text
ovh-eu
```

If another OVHcloud API endpoint is required, change `OVH_ENDPOINT` accordingly.

---

# 6. Credential security

Never store the following in Git:

```text
OVH_APPLICATION_KEY
OVH_APPLICATION_SECRET
OVH_CONSUMER_KEY
```

Never commit:

```text
terraform.tfvars
*.tfstate
*.tfstate.*
.env
```

The repository `.gitignore` already excludes these files.

For production, credentials should preferably be stored in a secret manager or CI/CD secret store.

Recommended future architecture:

```text
Git repository
      │
      ▼
CI/CD
      │
      │ secrets
      ▼
OVH API
```

---

# 7. Initial repository creation

Create the directory structure with:

```bash
mkdir -p ovh-siteinstitutionnel/{bootstrap,environments/{dev,prod},modules/{ovh-project,iam},scripts}

touch ovh-siteinstitutionnel/README.md
touch ovh-siteinstitutionnel/.gitignore
touch ovh-siteinstitutionnel/Makefile

touch ovh-siteinstitutionnel/bootstrap/README.md

touch ovh-siteinstitutionnel/environments/dev/{main.tf,variables.tf,terraform.tfvars.example,outputs.tf}
touch ovh-siteinstitutionnel/environments/prod/{main.tf,variables.tf,terraform.tfvars.example,outputs.tf}

touch ovh-siteinstitutionnel/modules/ovh-project/{main.tf,variables.tf,outputs.tf}
touch ovh-siteinstitutionnel/modules/iam/{main.tf,variables.tf,outputs.tf}

touch ovh-siteinstitutionnel/scripts/{init.sh,generate-password.sh}

chmod +x ovh-siteinstitutionnel/scripts/*.sh
```

Then:

```bash
cd ovh-siteinstitutionnel
```

---

# 8. Terraform or OpenTofu

This repository is designed to work with either:

```text
Terraform
```

or:

```text
OpenTofu
```

Examples below use:

```bash
terraform
```

If OpenTofu is used, replace:

```bash
terraform
```

with:

```bash
tofu
```

For example:

```bash
tofu init
tofu plan
tofu apply
```

---

# 9. Provider

The OVHcloud Terraform provider is:

```hcl
terraform {
  required_version = ">= 1.6.0"

  required_providers {
    ovh = {
      source  = "ovh/ovh"
      version = "~> 2.25"
    }
  }
}
```

The provider is initialized using:

```hcl
provider "ovh" {
  endpoint = "ovh-eu"
}
```

The credentials themselves should come from environment variables.

---

# 10. Bootstrap responsibilities

The bootstrap is responsible for account-level infrastructure.

The initial resources are:

```text
OVHcloud Account
│
├── vRack
│
├── Public Cloud project
│   └── SiteInstitutionnel Dev
│
└── IAM
    ├── Group
    │   └── npsiovh_DevOps_Groupe
    │
    └── User
        └── mounaim
```

The production project is then associated with the existing vRack.

---

# 11. vRack

The initial vRack is:

```text
SiteInstitutionnel-vRack
```

Example:

```text
pn-XXXXXXXXXXXX
```

The vRack is shared between the environments:

```text
                    SiteInstitutionnel-vRack
                             │
                ┌────────────┴────────────┐
                │                         │
          Dev Public Cloud          Prod Public Cloud
             Project                   Project
```

This allows private networking to be expanded later.

---

# 12. Public Cloud projects

The target projects are:

```text
SiteInstitutionnel Dev
SiteInstitutionnel Prd
```

Recommended final naming:

```text
SiteInstitutionnel Dev
SiteInstitutionnel Prod
```

Each environment has its own Public Cloud project.

This provides a clean separation between:

```text
DEV
```

and:

```text
PROD
```

while the vRack provides shared private connectivity.

---

# 13. IAM

The landing zone creates:

```text
npsiovh_DevOps_Groupe
```

and:

```text
mounaim
```

The relationship is:

```text
npsiovh_DevOps_Groupe
          │
          └── mounaim
```

The group receives the Public Cloud administrative IAM policy.

---

# 14. IAM user

The IAM user is:

```text
mounaim
```

The user's email is configurable.

Example:

```hcl
iam_user_email = "mounaim@example.com"
```

Replace this placeholder with the actual email address.

The initial password is also configurable.

Do not commit the password.

---

# 15. Public Cloud permissions

The requirement is:

```text
mounaim
    │
    ▼
npsiovh_DevOps_Groupe
    │
    ▼
Public Cloud administrator
```

The intended permission scope is Public Cloud rather than unrestricted administration of every OVHcloud service.

This distinction is important.

The desired model is:

```text
Public Cloud
    ├── Dev
    └── Prod
```

rather than:

```text
Entire OVHcloud account
    ├── Public Cloud
    ├── DNS
    ├── Domains
    ├── VPS
    ├── Bare Metal
    ├── Storage
    └── Everything else
```

This follows the principle of least privilege.

---

# 16. Terraform variables

Development variables are stored in:

```text
environments/dev/terraform.tfvars
```

This file must not be committed.

An example is provided:

```text
environments/dev/terraform.tfvars.example
```

Copy it:

```bash
cp environments/dev/terraform.tfvars.example \
   environments/dev/terraform.tfvars
```

Then edit:

```bash
vi environments/dev/terraform.tfvars
```

Example:

```hcl
ovh_endpoint = "ovh-eu"

ovh_subsidiary = "fr"

project_name = "SiteInstitutionnel Dev"

vrack_name = "SiteInstitutionnel-vRack"

vrack_description = "Shared vRack for SiteInstitutionnel Dev and Prod"

payment_mean = "default-payment-mean"

project_plan_code = "project.2018"

iam_group_name = "npsiovh_DevOps_Groupe"

iam_user_login = "mounaim"

iam_user_email = "mounaim@example.com"

iam_user_password = "CHANGE_ME"
```

---

# 17. Generate IAM password

A helper script is available:

```bash
./scripts/generate-password.sh
```

Example:

```bash
$ ./scripts/generate-password.sh

Generated password:

XXXXXXXXXXXXXXXXXXXXXXXX

Store it in your secret manager.
Do NOT commit it to Git.
```

Use the generated value for the IAM user.

---

# 18. Initialize development

Move to the development environment:

```bash
cd environments/dev
```

Initialize Terraform:

```bash
terraform init
```

Or OpenTofu:

```bash
tofu init
```

---

# 19. Validate configuration

Run:

```bash
terraform fmt -recursive
```

Then:

```bash
terraform validate
```

Expected result:

```text
Success! The configuration is valid.
```

---

# 20. Create the development plan

Run:

```bash
terraform plan
```

Review the planned resources carefully.

The plan should contain resources for:

```text
vRack
Public Cloud project
IAM group
IAM user
IAM policy
```

Do not apply the configuration if Terraform proposes unexpected destructive operations.

---

# 21. Apply development

Once the plan has been reviewed:

```bash
terraform apply
```

Confirm with:

```text
yes
```

Terraform will create the landing-zone resources.

---

# 22. Outputs

After a successful deployment:

```bash
terraform output
```

Expected outputs include values similar to:

```text
vrack_service_name
public_cloud_project_id
public_cloud_project_name
public_cloud_project_urn
iam_group
iam_group_urn
iam_user
iam_user_urn
```

The exact IDs and URNs are generated by OVHcloud.

---

# 23. Production bootstrap

Production should use the same reusable modules.

Move to:

```bash
cd environments/prod
```

Create the variables file:

```bash
cp terraform.tfvars.example terraform.tfvars
```

Set the vRack service name:

```hcl
vrack_service_name = "pn-XXXXXXXXXXXX"
```

where:

```text
pn-XXXXXXXXXXXX
```

is the vRack created during the initial bootstrap.

Initialize:

```bash
terraform init
```

Validate:

```bash
terraform validate
```

Create a plan:

```bash
terraform plan
```

Review carefully.

Then:

```bash
terraform apply
```

---

# 24. Production protection

Production should be treated differently from development.

Recommended protections include:

```text
Production
├── deletion protection
├── restricted IAM access
├── separate state
├── approval before apply
├── backup
└── monitoring
```

Do not give developers unrestricted production administration unless required.

---

# 25. Terraform state

Terraform state contains infrastructure information and potentially sensitive values.

Do not store production state in Git.

Bad:

```text
Git
└── terraform.tfstate
```

Recommended:

```text
Terraform
    │
    ▼
Remote state
    │
    └── OVHcloud Object Storage / S3-compatible backend
```

The development and production environments should have separate state:

```text
tfstate/
├── siteinstitutionnel/dev.tfstate
└── siteinstitutionnel/prod.tfstate
```

Remote state should be implemented before multiple engineers or CI/CD pipelines start modifying the infrastructure.

---

# 26. Recommended state separation

Never use a single state file for the entire landing zone.

Recommended:

```text
State
│
├── bootstrap
│
├── dev
│
└── prod
```

This prevents an accidental operation against one environment from affecting another environment's state.

---

# 27. Recommended Git workflow

Recommended repository workflow:

```text
feature branch
      │
      ▼
Pull Request
      │
      ▼
terraform fmt
      │
      ▼
terraform validate
      │
      ▼
terraform plan
      │
      ▼
Code review
      │
      ▼
Approval
      │
      ▼
terraform apply
```

For production:

```text
Pull Request
      │
      ▼
Plan
      │
      ▼
Manual approval
      │
      ▼
Apply
```

---

# 28. CI/CD

A future CI/CD pipeline should execute:

```text
terraform fmt -check
terraform init
terraform validate
terraform plan
terraform apply
```

Production should require manual approval before:

```text
terraform apply
```

The CI/CD runner should authenticate using a dedicated OVHcloud automation identity.

Do not use a personal API credential for production CI/CD.

---

# 29. Human IAM vs Terraform IAM

There are two different identities involved.

## Human

```text
mounaim
```

This is the human administrator.

## Terraform

Terraform uses:

```text
OVH_APPLICATION_KEY
OVH_APPLICATION_SECRET
OVH_CONSUMER_KEY
```

These credentials authenticate the automation process.

Conceptually:

```text
                OVHcloud API
                     ▲
                     │
          ┌──────────┴──────────┐
          │                     │
      Terraform              mounaim
      automation              human
          │                     │
     API credentials         IAM login
```

These should not be confused.

---

# 30. Security recommendations

## Never commit secrets

Never commit:

```text
application_secret
consumer_key
IAM password
private keys
Terraform state
```

## Use secret management

Preferred:

```text
CI/CD secrets
Vault
Cloud secret manager
Password manager
```

rather than:

```text
terraform.tfvars
```

for production credentials.

---

# 31. Network architecture roadmap

The initial bootstrap only creates the foundation.

The next phase should introduce private networking.

Recommended target:

```text
                         vRack
                           │
             ┌─────────────┴─────────────┐
             │                           │
            DEV                         PROD
             │                           │
       Private Network              Private Network
             │                           │
          Subnets                      Subnets
             │                           │
       ┌─────┴─────┐               ┌─────┴─────┐
       │           │               │           │
      APP         DB              APP         DB
```

---

# 32. VLAN strategy

A possible VLAN strategy:

```text
VLAN 10
DEV

VLAN 20
PROD

VLAN 30
MANAGEMENT

VLAN 40
SHARED SERVICES
```

The exact VLAN numbers should be decided before implementing the networking module.

---

# 33. Recommended private IP ranges

Example:

```text
DEV

10.10.0.0/16
```

and:

```text
PROD

10.20.0.0/16
```

Possible subnet structure:

```text
DEV
├── 10.10.10.0/24
│   └── application
│
├── 10.10.20.0/24
│   └── database
│
└── 10.10.30.0/24
    └── management
```

Production:

```text
PROD
├── 10.20.10.0/24
│   └── application
│
├── 10.20.20.0/24
│   └── database
│
└── 10.20.30.0/24
    └── management
```

These are placeholders and must be adapted to the organization's existing IP plan.

---

# 34. Future modules

The repository should eventually contain modules such as:

```text
modules/
├── iam/
├── ovh-project/
├── network/
├── private-network/
├── subnet/
├── gateway/
├── kubernetes/
├── registry/
├── database/
├── object-storage/
├── dns/
├── monitoring/
└── backup/
```

Each module should have:

```text
main.tf
variables.tf
outputs.tf
```

and optionally:

```text
README.md
```

---

# 35. Kubernetes

If Kubernetes is part of the application platform, a future architecture could be:

```text
SiteInstitutionnel Dev
│
├── Private Network
│
├── Managed Kubernetes
│   ├── control plane
│   └── worker pools
│
├── Container Registry
│
├── Database
│
└── Gateway
```

Production should use a separate Kubernetes cluster:

```text
SiteInstitutionnel Prod
│
├── Private Network
│
├── Managed Kubernetes
│   ├── control plane
│   └── worker pools
│
├── Container Registry
│
├── Database
│
└── Gateway
```

---

# 36. Database

Databases should preferably remain private.

Recommended:

```text
Internet
   │
   X
   │
Database
```

rather than:

```text
Internet
   │
   ▼
Public database
```

Application workloads should access the database through the private network.

---

# 37. Public ingress

A future production ingress architecture may look like:

```text
Internet
    │
    ▼
OVHcloud Gateway / Load Balancer
    │
    ▼
Kubernetes / Application
    │
    ▼
Private Database
```

The database should not be directly exposed to the Internet.

---

# 38. DNS

DNS should be managed separately from application infrastructure where practical.

For example:

```text
example.com
│
├── dev.example.com
│
└── www.example.com
```

Production:

```text
example.com
```

Development:

```text
dev.example.com
```

The actual domain is currently a placeholder.

Replace it with:

```text
YOUR_DOMAIN.example
```

---

# 39. Monitoring

The landing zone should eventually include:

```text
Monitoring
│
├── infrastructure metrics
├── Kubernetes metrics
├── application metrics
├── logs
└── alerts
```

Production alerts should cover at least:

- CPU
- memory
- disk
- network
- Kubernetes node health
- pod health
- database availability
- backup failures
- certificate expiration
- gateway/load-balancer health

---

# 40. Backup

Production must have an explicit backup strategy.

At minimum:

```text
Production
│
├── application backup
├── database backup
├── Kubernetes backup
└── infrastructure recovery plan
```

Backup retention and recovery objectives must be defined separately.

---

# 41. Disaster recovery

The landing zone should eventually document:

```text
RPO
RTO
backup retention
restore procedure
regional recovery
dependency recovery
```

Example placeholders:

```text
RPO: TBD
RTO: TBD
```

These values must be decided by the application/business owners.

---

# 42. Production access model

Recommended initial model:

```text
npsiovh_DevOps_Groupe
│
├── mounaim
├── devops-user-02
└── devops-user-03
```

Production access should be controlled.

For example:

```text
Developer
    │
    └── Dev administrator

DevOps
    │
    ├── Dev administrator
    └── Prod administrator

Auditor
    │
    └── Read-only
```

The exact policy model should be implemented once the production resource structure is finalized.

---

# 43. Naming convention

Recommended naming convention:

```text
SiteInstitutionnel-<environment>-<resource>
```

Examples:

```text
SiteInstitutionnel-vRack

SiteInstitutionnel-Dev

SiteInstitutionnel-Prod

SiteInstitutionnel-Dev-Network

SiteInstitutionnel-Prod-Network

SiteInstitutionnel-Dev-K8s

SiteInstitutionnel-Prod-K8s
```

IAM:

```text
npsiovh_DevOps_Groupe
```

User:

```text
mounaim
```

---

# 44. Tags / labels

Where supported, resources should eventually use consistent metadata.

Recommended:

```text
environment = dev
project     = siteinstitutionnel
managed_by  = terraform
owner       = devops
```

Production:

```text
environment = prod
project     = siteinstitutionnel
managed_by  = terraform
owner       = devops
```

---

# 45. Destruction policy

Development:

```bash
terraform destroy
```

may be acceptable when intentionally cleaning up temporary infrastructure.

Production:

```bash
terraform destroy
```

should be strongly restricted.

Production deletion should require:

```text
Pull Request
+
Review
+
Approval
+
Explicit change process
```

Production resources should also use provider-supported deletion protection where appropriate.

---

# 46. Terraform formatting

Before committing:

```bash
terraform fmt -recursive
```

Check:

```bash
terraform fmt -check -recursive
```

---

# 47. Terraform validation

Run:

```bash
terraform validate
```

before every Pull Request.

---

# 48. Terraform plan

Always inspect:

```bash
terraform plan
```

before:

```bash
terraform apply
```

Never blindly apply a plan containing:

```text
destroy
replace
```

against production.

---

# 49. Makefile

The repository provides shortcuts:

```bash
make init-dev
make plan-dev
make apply-dev
make destroy-dev

make init-prod
make plan-prod
make apply-prod
make destroy-prod
```

These commands simply execute Terraform from the correct environment directory.

---

# 50. Development workflow

Typical development workflow:

```bash
cd environments/dev

terraform fmt
terraform init
terraform validate
terraform plan
terraform apply
```

Or:

```bash
make init-dev
make plan-dev
make apply-dev
```

---

# 51. Production workflow

Production should be more controlled:

```bash
cd environments/prod

terraform fmt
terraform init
terraform validate
terraform plan
```

Review the plan.

After approval:

```bash
terraform apply
```

---

# 52. Troubleshooting

## Authentication failure

Check:

```bash
echo "$OVH_ENDPOINT"
echo "$OVH_APPLICATION_KEY"
```

Do not print:

```bash
OVH_APPLICATION_SECRET
OVH_CONSUMER_KEY
```

in shared logs.

Verify that the API credentials are valid and authorized.

---

## Project creation failure

Verify:

- OVHcloud account is active
- payment method exists
- selected subsidiary is correct
- selected Public Cloud plan is available
- API credentials can create Public Cloud projects

---

## vRack association failure

Verify:

```text
vRack exists
+
vRack service name is correct
+
Public Cloud project is being created with the correct vRack configuration
```

The expected vRack identifier generally looks like:

```text
pn-XXXXXXXXXXXX
```

---

## IAM failure

Verify:

- IAM is enabled for the account
- IAM group name is valid
- IAM user login is available
- email address is valid
- IAM credentials have permission to create IAM resources

---

# 53. State recovery

Never delete Terraform state manually unless the consequences are fully understood.

If a resource exists in OVHcloud but is missing from Terraform state, use:

```bash
terraform import
```

where supported.

Example workflow:

```bash
terraform state list
```

Inspect:

```bash
terraform state show <resource>
```

Do not manually modify the state JSON.

---

# 54. Importing existing OVHcloud resources

If the vRack or Public Cloud project already exists, do not create a second resource.

Instead:

1. identify the existing OVHcloud resource
2. add the corresponding Terraform resource
3. import it into state
4. run `terraform plan`
5. reconcile differences

Example:

```bash
terraform import <resource-address> <resource-id>
```

The exact import identifier depends on the OVHcloud resource.

---

# 55. Bootstrap vs application infrastructure

This repository should remain clearly separated into:

```text
Landing Zone
```

and:

```text
Application Infrastructure
```

The landing zone owns:

```text
vRack
Public Cloud projects
IAM
Networking foundations
shared infrastructure
```

Application repositories should own application-specific resources where appropriate.

Example:

```text
landingzone/
    networking/
    iam/
    projects/

application/
    kubernetes/
    deployment/
    ingress/
    database/
```

---

# 56. Ownership

Recommended ownership:

```text
Landing Zone
    DevOps / Platform team

Application infrastructure
    Application / DevOps team

Application deployment
    Application team / CI/CD
```

---

# 57. Security baseline

Before production workloads are deployed, confirm:

```text
[ ] API credentials stored securely
[ ] Remote Terraform state configured
[ ] CI/CD identity created
[ ] IAM groups defined
[ ] Production access restricted
[ ] Network segmentation implemented
[ ] Private databases
[ ] Backups configured
[ ] Monitoring configured
[ ] Alerts configured
[ ] Disaster recovery documented
[ ] Production deletion protection enabled
```

---

# 58. Initial deployment checklist

## OVHcloud

```text
[ ] OVHcloud account ready
[ ] Public Cloud enabled
[ ] Payment method configured
[ ] API credentials available
[ ] Correct OVH subsidiary selected
```

## Terraform

```text
[ ] Terraform/OpenTofu installed
[ ] OVH provider initialized
[ ] API credentials exported
[ ] repository initialized
```

## IAM

```text
[ ] npsiovh_DevOps_Groupe created
[ ] mounaim created
[ ] IAM policy created
[ ] Public Cloud permissions validated
```

## Networking

```text
[ ] vRack created
[ ] Dev project attached
[ ] Prod project attached
[ ] VLAN/IP plan defined
[ ] Private networks planned
```

## Production

```text
[ ] Production project created
[ ] Production access reviewed
[ ] Remote state configured
[ ] Backup strategy defined
[ ] Monitoring defined
[ ] DR strategy defined
```

---

# 59. Known placeholders

The following values must be replaced before production use:

```text
mounaim@example.com
CHANGE_ME_USE_A_SECRET_MANAGER
pn-XXXXXXXXXXXX
YOUR_DOMAIN.example
project.2018
default-payment-mean
```

The exact Public Cloud plan code should be verified against the OVHcloud account and region before applying.

---

# 60. Recommended next implementation phases

## Phase 1 — Account bootstrap

```text
[x] vRack
[x] Dev Public Cloud project
[x] IAM group
[x] IAM user
[x] Public Cloud IAM policy
```

## Phase 2 — Production foundation

```text
[ ] Prod/Prd Public Cloud project
[ ] Prod ↔ vRack
[ ] Production deletion protection
[ ] Remote state
```

## Phase 3 — Networking

```text
[ ] VLANs
[ ] Private networks
[ ] Subnets
[ ] Gateway
[ ] Load balancer
[ ] DNS
```

## Phase 4 — Platform

```text
[ ] Kubernetes
[ ] Container Registry
[ ] Database
[ ] Object Storage
[ ] Monitoring
[ ] Logging
```

## Phase 5 — CI/CD

```text
[ ] Git repository
[ ] CI pipeline
[ ] Terraform/OpenTofu validation
[ ] Plan
[ ] Approval
[ ] Apply
```

## Phase 6 — Security hardening

```text
[ ] Dedicated Terraform identity
[ ] Least privilege IAM
[ ] Secret management
[ ] Production access control
[ ] Audit
[ ] Backup
[ ] Disaster recovery
```

---

# 61. Final target architecture

The final landing zone should evolve toward:

```text
                                  OVHcloud Account
                                         │
                    ┌────────────────────┴────────────────────┐
                    │                                         │
                   IAM                                       vRack
                    │                                         │
          ┌─────────┴──────────┐                 ┌────────────┴────────────┐
          │                    │                 │                         │
       DevOps                 ReadOnly          DEV                       PROD
       Group                  Group              │                         │
          │                                      │                         │
       mounaim                           Private Network             Private Network
          │                                      │                         │
          │                              ┌───────┴───────┐         ┌───────┴───────┐
          │                              │               │         │               │
          │                             K8s             DB        K8s             DB
          │                              │               │         │               │
          │                           Registry        Private   Registry        Private
          │                              │               │         │               │
          └──────────────────────────────┴───────────────┴─────────┴───────────────┘
                                         │
                                      CI/CD
                                         │
                                  Terraform/OpenTofu
                                         │
                                  Remote State
```

The key principle is to keep **account-level bootstrap**, **environment infrastructure**, and **application deployment** separate.

---

# 62. First commands

Once the repository is populated:

```bash
cd ovh-siteinstitutionnel
```

Export your OVH credentials:

```bash
export OVH_ENDPOINT="ovh-eu"
export OVH_APPLICATION_KEY="YOUR_APPLICATION_KEY"
export OVH_APPLICATION_SECRET="YOUR_APPLICATION_SECRET"
export OVH_CONSUMER_KEY="YOUR_CONSUMER_KEY"
```

Create the development variables:

```bash
cp environments/dev/terraform.tfvars.example \
   environments/dev/terraform.tfvars
```

Generate an IAM password:

```bash
./scripts/generate-password.sh
```

Edit:

```bash
vi environments/dev/terraform.tfvars
```

Initialize:

```bash
cd environments/dev
terraform init
```

Validate:

```bash
terraform fmt
terraform validate
```

Plan:

```bash
terraform plan
```

Review the plan carefully.

Apply:

```bash
terraform apply
```

After successful deployment:

```bash
terraform output
```

The resulting outputs provide the identifiers needed for the next production/networking stages.

---

# 63. Important production note

This repository is a **landing-zone bootstrap**, not yet a complete production platform.

Before deploying production application workloads, the following should be implemented:

```text
Remote state
IAM least privilege
CI/CD
Private networking
Production isolation
Backup
Monitoring
Secrets management
Disaster recovery
```

Do not consider the environment production-ready solely because the Public Cloud project and IAM resources have been created.