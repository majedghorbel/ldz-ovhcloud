# Bootstrap and backend prerequisites

This directory documents prerequisites for Terraform; it is not a Terraform
root and does not own state. The S3-compatible bucket must exist before any
root can initialize its backend.

For the landing-zone architecture and normal workflows, see
[`../README.md`](../README.md).

## What is managed

Each root owns a separate remote state object in OVHcloud Object Storage:

| Root | Backend key | Purpose |
|---|---|---|
| `environments/shared-network` | `siteinstitutionnel/shared-network/terraform.tfstate` | Shared vRack |
| `environments/shared-iam` | `siteinstitutionnel/shared-iam/terraform.tfstate` | Account-wide IAM |
| `environments/dev` | `siteinstitutionnel/dev/terraform.tfstate` | Development Public Cloud project |
| `environments/prd` | `siteinstitutionnel/prd/terraform.tfstate` | Production project; not initialized or provisioned yet |

Future environments, such as Ppr, must have their own root and state key. They
should read the shared vRack output rather than creating another vRack.

## IAM source of truth

The shared IAM root reads `environments/shared-iam/iam-group-members.json`.
That roster declares group membership and user email; it does not contain
passwords. The `npsiovh_DevOps_Groupe` and `npsiovh_Platform_Users` groups are
both attached in Terraform to `npsiovh-public-cloud-admin`, which grants all
their members broad Public Cloud API administration across all Public Cloud
projects. This is not a Kubernetes-only permission. Verify the email
`john.doe@exemple.com` before creating John's account.

## Prerequisites

- Terraform 1.10 or later. The S3 backend uses `use_lockfile`.
- An OVHcloud API application key, application secret, and consumer key with
  the permissions required by the roots being run.
- OVHcloud S3-compatible access credentials for the state bucket. These are
  separate from OVH API credentials.
- AWS CLI for testing S3 profile access.
- Python 3 for the IAM additional-group-membership helper.

The provider endpoint alias used by this account is `ovh-eu`. Do not place API
or S3 credentials in this repository, `terraform.tfvars`, or JSON roster files.

## Configure OVH API credentials

Provide OVH API credentials through the environment or an approved secret
manager. For example, load them from your secret manager in the current shell:

```bash
export OVH_ENDPOINT="ovh-eu"
export OVH_APPLICATION_KEY="<from-secret-manager>"
export OVH_APPLICATION_SECRET="<from-secret-manager>"
export OVH_CONSUMER_KEY="<from-secret-manager>"
```

The IAM membership helper also needs API credentials with permission to list
group members and add/remove group memberships.

## Configure S3 credentials

The configured backend is:

```text
Bucket:   sacem-ovh-sites-institutionnels-tfstates
Region:   gra
Endpoint: https://s3.gra.io.cloud.ovh.net
Profile:  s3-ovh-gra
```

The bucket must be private, and versioning should be enabled for recovery.
Terraform enables server-side encryption and S3-native locking in each root.
The profile credentials need access to read/write the root state objects and
read/write/delete their `.tflock` objects.

Configure the S3 access key and secret using the OVH Object Storage credentials
in the AWS CLI profile:

```bash
aws configure --profile s3-ovh-gra
```

Use the OVH S3 access credentials when prompted; do not use OVH API application
credentials. Keep the local AWS credentials file private.

Before running Terraform, clear any stale AWS credential environment variables
and select the profile:

```bash
unset AWS_ACCESS_KEY_ID AWS_SECRET_ACCESS_KEY AWS_SESSION_TOKEN
export AWS_PROFILE=s3-ovh-gra
```

Verify access without printing credentials:

```bash
aws s3 ls s3://sacem-ovh-sites-institutionnels-tfstates \
  --profile s3-ovh-gra \
  --endpoint-url https://s3.gra.io.cloud.ovh.net \
  --region gra
```

If Terraform reports `InvalidAccessKeyId`, check that the correct S3 profile
is selected and that the AWS credential environment variables were unset.
OVH API credentials do not authenticate to the S3 backend.

## Initialize active roots

The shared IAM, shared-network, and Dev states are already remote. From a new
working copy, initialize each root separately after configuring the profile:

```bash
terraform -chdir=environments/shared-network init
terraform -chdir=environments/shared-iam init
terraform -chdir=environments/dev init
```

Initialization configures a root's backend; it does not apply infrastructure.
Review the root's plan before applying:

```bash
terraform -chdir=environments/shared-network plan
terraform -chdir=environments/shared-iam plan
terraform -chdir=environments/dev plan
```

Do not pass `-migrate-state` for these roots: their local state migrations
have already been completed. If Terraform reports that it found a local state
to migrate or asks an unexpected migration question, stop and inspect the
backend configuration and state before answering.

The Prd backend key is configured, but Prd is intentionally not initialized,
planned, or applied until production is ready and approved.

## Helper scripts

`scripts/generate-password.sh` and `scripts/init.sh` generate and print a
password; they do not initialize Terraform or configure credentials. Treat
their output as a secret and do not run them where terminal output is logged.
For Terraform user creation, prefer the non-echoing `getpass` prompt shown
below.

## Current ownership and safety notes

- `shared-network` is the only root that manages the vRack. The vRack state
  transfer from Dev is complete; do not repeat its import or the Dev
  `terraform state rm` commands.
- Dev and future environment roots read
  `data.terraform_remote_state.shared_network.outputs.vrack_service_name`.
- A vRack replacement or destroy in a plan is unexpected. Stop and review it;
  do not detach projects just to make a vRack termination succeed.
- IAM is account-wide and belongs only to `shared-iam`; do not recreate or
  manage IAM resources from Dev or Prd.
- Terraform state can contain user passwords and other sensitive values.
  Restrict bucket access, retain versioned backups, and do not commit state,
  saved plans, or credentials.

## IAM user passwords

For a user marked `"create": true`, pass the initial password through the
sensitive `TF_VAR_user_passwords` variable. This example prompts without
echoing the password or placing it in shell history:

```bash
export TF_VAR_user_passwords="$(python3 -c 'import getpass,json; print(json.dumps({"john": getpass.getpass("Initial password for john: ")}))')"
```

Run `terraform plan` and interactively approve `terraform apply` only after
reviewing the intended IAM changes. Then clear the variable:

```bash
unset TF_VAR_user_passwords
```

The provider stores the user password in Terraform state even though Terraform
marks the input sensitive. The state backend must be secured before creating
users. Never place passwords in the roster JSON, a committed file, shell
history, or a saved plan.