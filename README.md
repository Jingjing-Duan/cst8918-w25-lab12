# CST8918 Lab 12: Terraform CI/CD on Azure with GitHub Actions

This repository contains the team implementation for **Lab 12: Terraform CI/CD on Azure with GitHub Actions**. The lab demonstrates how Terraform infrastructure can be validated, planned, deployed, and monitored automatically through GitHub Actions.

## Team Members

| Full name | GitHub username | Main contributions |
|---|---|---|
| Jingjing Duan | [Jingjing-Duan](https://github.com/Jingjing-Duan) | GitHub repository configuration, branch protection, production environment, Terraform remote-state backend, Azure identities, OIDC federated credentials, and GitHub secrets |
| Khalid Amchat | [KhalidAlgonquin](https://github.com/KhalidAlgonquin) | Terraform application configuration, static-analysis workflow, Terraform Plan and Apply workflow, drift-detection workflow, testing, and documentation |

## Lab Objectives

The main objectives of this lab are to:

- Store Terraform state remotely in Azure Blob Storage.
- Protect the `main` branch through pull-request reviews.
- Authenticate GitHub Actions to Azure using OpenID Connect (OIDC).
- Apply least-privilege access by using separate Reader and Contributor identities.
- Run Terraform static tests whenever code is pushed.
- Run TFLint and Terraform Plan for pull requests.
- Deploy approved infrastructure changes after merging into `main`.
- Detect configuration drift between Terraform and Azure every day.

## Solution Overview

```mermaid
flowchart LR
    DEV[Developer branch] --> PUSH[Git push]
    PUSH --> STATIC[Static tests<br/>Validate, Format, tfsec]
    STATIC --> PR[Pull request to main]
    PR --> PLAN[TFLint and Terraform Plan<br/>Reader identity]
    PLAN --> REVIEW[Team review and approval]
    REVIEW --> MERGE[Merge to main]
    MERGE --> APPROVAL[Production environment approval]
    APPROVAL --> APPLY[Terraform Apply<br/>Contributor identity]
    APPLY --> AZURE[Azure infrastructure]
    AZURE --> DRIFT[Daily drift detection]
    DRIFT --> ISSUE[Create or close GitHub issue]
```

## Authentication and Authorization

GitHub Actions authenticates to Azure using **OIDC federated credentials**, so permanent client secrets are not stored in GitHub.

Two Microsoft Entra identities are used:

- **Reader identity:** used by Terraform Plan and drift detection.
- **Contributor identity:** used by Terraform Apply through the protected `production` environment.

The workflow reads the required values from GitHub repository and environment secrets:

```text
AZURE_CLIENT_ID
AZURE_SUBSCRIPTION_ID
AZURE_TENANT_ID
ARM_ACCESS_KEY
```

## GitHub Actions Workflows

### 1. Terraform Static Tests

The static-test workflow runs whenever code is pushed. It performs:

- `terraform init -backend=false`
- `terraform validate`
- `terraform fmt -check -recursive`
- `tfsec` security scanning
- SARIF result upload to GitHub

### 2. Terraform CI/CD

The CI/CD workflow runs on pull requests and pushes to `main`.

For a pull request, it performs:

- TFLint initialization and validation
- Terraform remote-backend initialization
- Terraform formatting verification
- Terraform Plan generation
- Plan artifact upload
- Terraform Plan publication in the pull request

After an approved pull request is merged into `main`, the workflow:

- Uses the protected `production` environment
- Waits for deployment approval
- Downloads the saved Terraform plan
- Runs `terraform apply`
- Creates or updates the Azure infrastructure

### 3. Terraform Drift Detection

The drift-detection workflow runs daily and can also be started manually. It compares the deployed Azure infrastructure with the Terraform configuration.

- Exit code `0`: no drift is detected.
- Exit code `2`: drift or pending changes are detected, and a GitHub issue is created or updated.
- Exit code `1`: Terraform Plan failed.

When the drift is resolved, the workflow automatically closes the related GitHub issue.

## Workflow Test

The completed pipeline is tested by creating an `infra-elements` branch and adding a virtual network and subnet to the Terraform application configuration.

The expected workflow is:

1. Push the branch to trigger static analysis.
2. Open a pull request to trigger TFLint and Terraform Plan.
3. Review the plan and approve the pull request.
4. Merge the pull request into `main`.
5. Approve the protected production deployment.
6. Run Terraform Apply.
7. Verify the resource group, virtual network, and subnet in Azure.
8. Run drift detection and verify that the deployed infrastructure matches the Terraform configuration.

### Successful Pull-Request Checks

The following screenshot shows the pull request with the successful workflow checks expanded.

![Successful pull-request checks](screenshots/pr-checks.png)

### Expanded Terraform Plan

The following screenshot shows the expanded Terraform Plan output generated for the pull request.

![Expanded Terraform Plan output](screenshots/pr-tf-plan.png)

### Drift Detection Test

To test the drift-detection workflow, a manual change was made in the Azure Portal. The following tag was added to the resource group `amch0001-a12-rg`:

```text
Drift = Yes
```

The drift-detection workflow identified a manual change to the Azure resource group and automatically created a GitHub issue containing the Terraform Plan output.

![Terraform drift issue created automatically](screenshots/drift-issue.png)

## References

- [Lab 12 instructions](https://github.com/rlmckenney/cst8918-a12)
- [Terraform documentation](https://developer.hashicorp.com/terraform/docs)
- [GitHub Actions documentation](https://docs.github.com/en/actions)
- [Microsoft: Connect GitHub Actions to Azure using OpenID Connect](https://learn.microsoft.com/en-ca/azure/developer/github/connect-from-azure?tabs=azure-cli%2Clinux#use-the-azure-login-action-with-openid-connect)
