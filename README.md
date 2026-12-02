# OVHcloud SiteInstitutionnel Landing Zone

Infrastructure as Code for the **SiteInstitutionnel** OVHcloud environment
using Terraform.

This repository manages the OVHcloud landing zone using separate Terraform
roots and remote state:

- OVHcloud vRack
- Public Cloud project for development
- Public Cloud project for production
- Shared vRack managed independently from workload environments
- vRack ↔ Public Cloud project associations
- Account-wide OVHcloud IAM groups, users, and group membership
- A Public Cloud administrative IAM policy shared by configured groups
- Separate remote Terraform state per root configuration
- Environment-specific configuration
- Reusable Terraform modules

The infrastructure is designed to evolve toward a complete landing zone including private networking, Kubernetes, databases, gateways, container registry, DNS, monitoring, and CI/CD.

---

## 1. Architecture

The current state ownership and desired account layout are:

```text
OVHcloud account
├── shared-iam state
│   ├── npsiovh-public-cloud-admin policy
│   │   ├── npsiovh_DevOps_Groupe
│   │   │   └── mounaim
│   │   └── npsiovh_Platform_Users
│   │       └── john
│   └── IAM roster: environments/shared-iam/iam-group-members.json
├── shared-network state
│   └── SiteInstitutionnel-vRack (pn-1393714)
├── dev state
│   └── SiteInstitutionnel Dev project ── attached to shared vRack
└── prd state (configured, not initialized or provisioned)
    └── future Prd project ── will use shared vRack
```

Future environments such as Ppr should get their own root and state while
consuming the same shared vRack output.

---

# 2. Environments

The repository has two workload environments and two account-wide roots:

```text
environments/
├── shared-network/
├── shared-iam/
├── dev/
└── prd/
```

`shared-network` owns the vRack used by Dev, Prd, and future environments.
Workload roots consume its `vrack_service_name` output from remote state.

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
│   ├── shared-network/
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   ├── terraform.tfvars.example
│   │   └── outputs.tf
│   │
│   ├── shared-iam/
│   │   ├── main.tf
│   │   └── iam-group-members.json
│   │
│   ├── dev/
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   ├── terraform.tfvars.example
│   │   └── outputs.tf
│   │
│   └── prd/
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
│       ├── outputs.tf
│       └── scripts/
│           └── manage_iam_group_membership.py
│
├── tests/
│   └── test_iam_group_membership.py
│
└── scripts/
    ├── init.sh
    └── generate-password.sh
```

---

# 4. Prerequisites

Before running Terraform, ensure the following are available.

## Required

- OVHcloud account
- OVHcloud Public Cloud access
- OVHcloud API credentials
- Terraform >= 1.10 (the S3 backend uses native lock files)
- Python 3
- Git
- Bash
- OpenSSL
- AWS CLI (for validating S3 profile access)

## OVHcloud API credentials

You already have:

```text
application_key
application_secret
consumer_key
```

These are used by Terraform to authenticate against the OVHcloud API.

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

# 7. Repository setup

The repository already contains the Terraform roots and reusable modules.
Clone the repository rather than recreating its directories:

```bash
git clone <repository-url> ovh-siteinstitutionnel
cd ovh-siteinstitutionnel
```

See [bootstrap/README.md](./bootstrap/README.md) for credentials, the S3
backend profile, state prerequisites, and safe initialization order.

---

# 8. Terraform

The repository is tested with Terraform v1.17.2 and requires Terraform 1.10
or later because the S3 backend uses the native `use_lockfile` option.
OpenTofu is not currently validated in this repository.

Examples use:

```bash
terraform
```

---

# 9. Provider

The OVHcloud Terraform provider is:

```hcl
terraform {
  required_version = ">= 1.10.0"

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

The shared and environment resources are separated by root:

```text
OVHcloud Account
│
├── shared-network state
│   └── vRack
│
├── shared-iam state
│   └── account-wide IAM
│
├── Dev state
│   └── SiteInstitutionnel Dev project attached to vRack
│
└── Prd/Ppr states
    └── projects attached to the same vRack
```

The shared vRack is created and managed only from
`environments/shared-network`. Dev, Prd, and future environment roots read its
service name from that root's remote-state output.

---

# 11. Shared vRack

The shared vRack is managed in its own root and state:

```text
SiteInstitutionnel-vRack
```

Example:

```text
pn-XXXXXXXXXXXX
```

The vRack is shared between workload environments:

```text
                    SiteInstitutionnel-vRack
                             │
                ┌────────────┴────────────┐
                │                         │
          Dev Public Cloud          Prd Public Cloud
             Project                   Project
                \                       /
                 \                     /
                  Future Ppr project
```

Each environment reads `vrack_service_name` from the shared-network S3 state.
This keeps ownership of shared networking independent of Dev, Prd, or a future
Ppr root.

The provider cannot reliably refresh all vRack create-time fields after
import. The resource deliberately ignores changes to `ovh_subsidiary`,
`payment_mean`, and `plan` to prevent replacement of the existing attached
vRack. `payment_mean` is deprecated by OVH; its warning is expected until the
provider configuration can remove it without proposing replacement.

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
SiteInstitutionnel Prd
```

Each environment has its own Public Cloud project.

This provides a clean separation between:

```text
DEV
```

and:

```text
PRD
```

while the vRack provides shared private connectivity.

---

# 13. IAM

IAM users and groups are managed once from:

```text
environments/shared-iam/iam-group-members.json
```

The JSON structure is group-first. Each group contains its users and their
email addresses:

```json
{
  "groups": [
    {
      "name": "npsiovh_DevOps_Groupe",
      "description": "DevOps administrators",
      "users": [
        {
          "username": "mounaim",
          "email": "mounaim@example.com"
        }
      ]
    },
    {
      "name": "npsiovh_Platform_Users",
      "description": "Platform users",
      "users": [
        {
          "username": "john",
          "email": "john.doe@exemple.com",
          "create": true,
          "description": "John Doe"
        }
      ]
    }
  ]
}
```

IAM users, groups, and memberships are account-wide and managed only in the
shared IAM Terraform root. Both Dev and Prod use these same groups. The JSON
file is the source of truth for group assignment and email. The OVHcloud
Terraform provider manages each user's primary group; additional memberships
are managed through the OVH IAM API. Repeat the same username and email under
each group to assign that user to multiple groups. The email must be identical
in every entry. The first group containing a user is that user's primary group.
Existing users are checked through the OVH API. A user marked `"create": true`
is created by Terraform and requires an initial password from the sensitive
`user_passwords` input, keyed by login. Never put passwords in the JSON roster
or commit them. OVH's provider stores the password in Terraform state, so only
create users after the shared IAM state is in a private, encrypted remote
backend. New groups can be created from the JSON, while existing groups must be
imported before applying.

The IAM module uses the `REGULAR` group role by default. Group role and IAM
policy permissions are separate controls; the attached policy determines the
Public Cloud actions members can perform.

For example, to add `mounaim` to a second group, add another group object and
include the same `username` and `email` in its `users` list.

The membership helper uses the `OVH_APPLICATION_KEY`,
`OVH_APPLICATION_SECRET`, and `OVH_CONSUMER_KEY` environment variables
described above. The API credentials must allow listing group members and
adding/removing users from groups. Terraform tracks these additional
memberships and adds or removes them when the JSON changes. Make membership
changes through the JSON; out-of-band changes in the OVH console are not
automatically detected by Terraform.

The shared IAM Terraform configuration attaches both the
`npsiovh_DevOps_Groupe` and `npsiovh_Platform_Users` groups to the
`npsiovh-public-cloud-admin` policy. This grants every member full Public Cloud
API administration across all Public Cloud projects, including Dev and Prd;
it is not limited to Kubernetes. Use `terraform plan` in the shared IAM root
to confirm whether configured IAM changes have been applied to the live account.

The `npsiovh_Platform_Users` group and the `john` IAM user are declared in the
roster. The Dev project currently has no Managed Kubernetes cluster. Since this
group receives the broad Public Cloud admin policy, John will have broad Public
Cloud permissions rather than a Kubernetes-only grant.

---

# 14. IAM state ownership

The IAM module has been moved out of Dev and is owned by the shared IAM root.
Its state is now in the shared IAM S3 backend. Do not repeat the old
`terraform state mv` command or manage IAM from Dev or Prd. The module's
`moved` blocks retain the existing group's and user's resource addresses.

The user resource has `prevent_destroy`; removing a user from the JSON does not
delete the OVH IAM account. Remove legacy `iam_*` settings from ignored local
environment `terraform.tfvars` files; the roster is now the source of truth.

---

# 15. Public Cloud permissions

The `npsiovh-public-cloud-admin` policy is attached to both groups:

```text
npsiovh-public-cloud-admin
   ├── npsiovh_DevOps_Groupe
   │       └── mounaim
   └── npsiovh_Platform_Users
           └── john
```

The policy allows `publicCloudProject:apiovh:*` on
`urn:v1:eu:resource:publicCloudProject:*`. Therefore, every member of either
group receives broad administrative access across all Public Cloud projects,
including Dev and Prd. It does not grant account-wide administration of
unrelated OVHcloud products, and it is not a Kubernetes-only policy.

This distinction is important.

The desired model is:

```text
Public Cloud
    ├── Dev
    └── Prd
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

This is an intentionally broad Public Cloud grant. Review it before adding
other users to either group.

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

The vRack name, description, and payment settings belong to
`environments/shared-network`, not the Dev project root. Remove any old
`vrack_name`, `vrack_description`, and `payment_mean` entries from the ignored
Dev `terraform.tfvars` file.

Example:

```hcl
ovh_endpoint = "ovh-eu"

ovh_subsidiary = "fr"

project_name = "SiteInstitutionnel Dev"

project_plan_code = "project.2018"
```

---

# 17. IAM password handling

The JSON roster does not contain passwords. Existing IAM users are verified
through the OVH API. A user marked `"create": true` is created by Terraform
using the sensitive `user_passwords` input after the shared IAM state has been
migrated to the encrypted remote backend. The password is stored in Terraform
state, so never put it in JSON, a committed file, or shell history.

For a new `john` account, enter the initial password without echo or shell
history, then plan and apply from the shared IAM root:

```bash
cd environments/shared-iam
export TF_VAR_user_passwords="$(python3 -c 'import getpass,json; print(json.dumps({"john": getpass.getpass("Initial password for john: ")}))')"
terraform plan
```

Apply only after reviewing the plan:

```bash
terraform apply
unset TF_VAR_user_passwords
```

Use the password variable only while creating users. Terraform marks it
sensitive in output, but the provider stores the password in state. Keep the
remote state encrypted and restrict access. Do not save plan files containing
the password.

---

## Shared IAM workflow

IAM is planned and applied once from the shared root. Configure the S3 profile
as described in [bootstrap/README.md](./bootstrap/README.md), then run:

```bash
cd environments/shared-iam
terraform init
terraform plan
```

Apply after reviewing the plan:

```bash
terraform apply
```

Development and production project infrastructure remain separate.

# 18. Initialize development

```bash
cd environments/dev
```

Initialize Terraform:

```bash
terraform init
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
Public Cloud project
```

The vRack ownership transfer is complete: `environments/shared-network` owns
the vRack, and Dev reads its service name from remote state. The last Dev plan
after the transfer reported no changes. Continue to plan shared networking and
IAM from their own roots.

Do not apply the configuration if Terraform proposes unexpected destructive operations.

---

# 21. Apply development

Apply Dev only when its reviewed plan contains the changes you intend:

```bash
terraform apply
```

Confirm with:

```text
yes
```

Terraform will create or update the Dev project resources.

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
```

IAM outputs are available from the shared IAM root; exact IDs and URNs are
generated by OVHcloud.

---

# 23. Production bootstrap

Production should use the same reusable modules.

The Prd root and its S3 backend key are configured, but Prd is intentionally
not initialized, planned, or applied yet. Do not run these commands until the
production environment is ready and approved.

Move to:

```bash
cd environments/prd
```

Create the variables file:

```bash
cp terraform.tfvars.example terraform.tfvars
```

The Prd root reads the shared vRack service name from
`environments/shared-network` remote state; do not duplicate it in Prd
variables. A future Ppr root should use the same remote-state output and have
its own backend key.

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

IAM membership and Public Cloud IAM permissions for Prod come from the shared
configuration in `environments/shared-iam`. Do not add a separate IAM module
or duplicate the IAM JSON in the production state.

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

Each Terraform root has a separate state object in the same private bucket:

```text
siteinstitutionnel/
├── dev/terraform.tfstate
├── prd/terraform.tfstate
├── shared-network/terraform.tfstate
└── shared-iam/terraform.tfstate
```

The configured keys are:

| Root | S3 state key | Current status |
|---|---|---|
| `shared-network` | `siteinstitutionnel/shared-network/terraform.tfstate` | Initialized; owns the shared vRack |
| `shared-iam` | `siteinstitutionnel/shared-iam/terraform.tfstate` | Initialized; owns account-level IAM |
| `dev` | `siteinstitutionnel/dev/terraform.tfstate` | Initialized; owns the Dev project |
| `prd` | `siteinstitutionnel/prd/terraform.tfstate` | Backend configured, not initialized or provisioned |
| Future `ppr` | `siteinstitutionnel/ppr/terraform.tfstate` | Create a separate root and key when needed |

The bucket is `sacem-ovh-sites-institutionnels-tfstates`, using region `gra`
and endpoint `https://s3.gra.io.cloud.ovh.net`. Every root enables server-side
encryption and S3-native state locking. Keep the bucket private and enable
versioning so previous state objects can be recovered. S3 credentials are
separate from OVH API credentials; see [bootstrap/README.md](./bootstrap/README.md).

Backends belong to root configurations. Child modules such as `ovh-project`
inherit the state of the environment root that calls them; they cannot own a
separate backend. Dev, Prd, and future environment roots read the
`vrack_service_name` output from `shared-network`.

## Completed vRack state transfer

The vRack ownership split was completed on 2026-12-02:

- The existing vRack (`pn-1393714`) is in the `shared-network` state.
- The vRack resource and its order data sources were removed from the Dev
  state with `terraform state rm`; this did not detach or delete the vRack.
- The shared-network output is `pn-1393714`.
- The shared-network plan and the Dev plan both reported no infrastructure
  changes after the transfer.

Do not repeat the import or the Dev `state rm` commands. The
`ovh_vrack.siteinstitutionnel` lifecycle ignores imported create-time fields
that the provider does not reliably refresh; removing that protection could
cause Terraform to propose replacing the attached vRack. Stop and review any
future plan that proposes vRack replacement or destruction.

The Dev backup created before the transfer was stored outside the repository
with restrictive permissions. Retain it until the remote states have been
backed up and verified according to your state-retention policy.

---

# 26. Recommended state separation

Never use a single state file for the entire landing zone.

Recommended:

```text
State
│
├── shared-network
│
├── shared-iam
│
├── dev
│
├── prd
│
└── ppr (future)
```

The bootstrap guide describes prerequisites; it is not a Terraform state root.
Separate state prevents an operation in one root from changing another root's
resources.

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
            DEV                         PRD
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
PRD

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
PRD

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
PRD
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
SiteInstitutionnel Prd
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
    └── Prd administrator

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

SiteInstitutionnel-Prd

SiteInstitutionnel-Dev-Network

SiteInstitutionnel-Prd-Network

SiteInstitutionnel-Dev-K8s

SiteInstitutionnel-Prd-K8s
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
environment = prd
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
make init-iam
make plan-iam
make apply-iam

make init-network
make plan-network
make apply-network

make init-dev
make plan-dev
make apply-dev
make destroy-dev

make init-prd
make plan-prd
make apply-prd
make destroy-prd
```

These commands execute Terraform from the corresponding root. The Prd targets
exist for future use; do not run them until Prd is ready and approved.

---

# 50. Development workflow

Typical development workflow:

```bash
cd environments/dev

terraform init
terraform fmt -check
terraform validate
terraform plan
```

Apply only after reviewing a plan with the intended changes:

```bash
terraform apply
```

---

# 51. Production workflow

Prd has a configured backend and Terraform root, but it is intentionally not
initialized or provisioned. When Prd is approved and ready, use the same
review-first workflow:

```bash
cd environments/prd

terraform fmt
terraform init
terraform validate
terraform plan
```

Review the plan, then apply only after approval:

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

The existing vRack is already imported into `shared-network`; do not import it
again. See section 25 for the completed state transfer.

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
[ ] Terraform 1.10 or later installed
[ ] OVH provider initialized
[ ] API credentials exported
[ ] repository initialized
```

## IAM

```text
[x] Existing DevOps group, mounaim, and policy adopted into shared IAM state
[ ] Verify Platform Users group, John, and policy attachment in shared IAM plan
[ ] Review the broad Public Cloud permissions granted to both groups
```

## Networking

```text
[x] Existing vRack managed from shared-network state
[x] Dev project attached
[ ] Prd project attached
[ ] Future Ppr project attached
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

# 59. Values to confirm

Confirm environment-specific values before applying:

```text
project.2018
default-payment-mean
```

Verify that the Public Cloud plan code is available in the target account and
region. The `payment_mean` argument is deprecated by OVH. The roster currently
declares John's email as `john.doe@exemple.com`; verify that address is correct
before creating his account.

---

# 60. Recommended next implementation phases

## Phase 1 — Account bootstrap

```text
[x] Import vRack into shared-network state
[x] Dev Public Cloud project
[x] Existing DevOps group, user, and policy in shared IAM state
[ ] Verify Platform Users group, John, and policy membership against live state
```

## Phase 2 — Production foundation

```text
[ ] Prd Public Cloud project
[ ] Prd ↔ vRack
[ ] Production deletion protection
[x] Prd backend key configured (not initialized)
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
[ ] Terraform validation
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

The target landing zone may evolve toward:

```text
                                  OVHcloud Account
                                         │
                    ┌────────────────────┴────────────────────┐
                    │                                         │
                   IAM                                       vRack
                    │                                         │
          ┌─────────┴──────────┐                 ┌────────────┴────────────┐
          │                    │                 │                         │
       DevOps              Platform Users       DEV                       PRD
       Group                  Group              │                         │
          │                    │                 │                         │
       mounaim                john        Private Network             Private Network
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
                                  Terraform
                                         │
                                  Remote State
```

The key principle is to keep **account-level bootstrap**, **environment infrastructure**, and **application deployment** separate.

---

# 62. First commands

Start with [bootstrap/README.md](./bootstrap/README.md) to configure the
separate OVH API and S3 credentials. Do not copy credentials into Terraform
variable files.

The shared-network, shared-iam, and Dev roots use remote S3 state. Initialize
and review them independently:

```bash
terraform -chdir=environments/shared-network init
terraform -chdir=environments/shared-network plan

terraform -chdir=environments/shared-iam init
terraform -chdir=environments/shared-iam plan

terraform -chdir=environments/dev init
terraform -chdir=environments/dev plan
```

Apply a root only after reviewing a plan with the intended changes:

```bash
terraform -chdir=environments/shared-iam apply
```

For first-time creation of a user marked `"create": true`, set the sensitive
`TF_VAR_user_passwords` variable using the password prompt in section 17 before
planning and applying the IAM root. Unset it immediately afterward.

The Dev project currently plans clean after the shared-vRack state transfer;
there is no need to apply it when the plan has no changes. The Prd root is
configured but intentionally remains uninitialized until production is ready.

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