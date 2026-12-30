<!-- BEGIN_TF_DOCS -->
![CrowdStrike Asset Inventory Terraform Module for GCP](https://raw.githubusercontent.com/CrowdStrike/falconpy/main/docs/asset/cs-logo.png)

[![Twitter URL](https://img.shields.io/twitter/url?label=Follow%20%40CrowdStrike&style=social&url=https%3A%2F%2Ftwitter.com%2FCrowdStrike)](https://twitter.com/CrowdStrike)

## Introduction

This Terraform module configures Google Cloud IAM permissions required for CrowdStrike's Cloud Security Posture Management (CSPM) asset inventory scanning. It grants the necessary viewer roles to CrowdStrike's federated identity at the organization, folder, or project level, and enables required Google Cloud APIs for asset discovery and security assessment.

## Usage

```hcl
terraform {
  required_version = ">= 1.5.0"

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = ">= 5.0"
    }
  }
}

provider "google" {
  project = "your-csmp-infrastructure-project"
}

module "asset_inventory" {
  source = "CrowdStrike/terraform-google-cloud-registration//modules/asset-inventory"

  # CrowdStrike IAM Principal (from workload-identity module output)
  wif_iam_principal = "principal://iam.googleapis.com/projects/123456789/locations/global/workloadIdentityPools/cs-wif-pool-12345/subject/arn:aws:sts::111111111111:assumed-role/CrowdStrikeConnectorRoleName/unique-registration-id"

  # Registration Scope - Organization Level
  registration_type = "organization"
  organization_id   = "123456789012"

  # Projects discovered by project-discovery module
  discovered_projects = [
    "project-1",
    "project-2",
    "project-3"
  ]

  # Optional: Folder registration (alternative to organization)
  # registration_type = "folder"
  # folder_ids = ["123456789", "987654321"]

  # Optional: Project registration (alternative to organization/folder)
  # registration_type = "project"
  # project_ids = ["project-1", "project-2"]
}
```

## Providers

| Name | Version |
|------|---------|
| <a name="provider_google"></a> [google](#provider\_google) | >= 5.0 |
| <a name="provider_random"></a> [random](#provider\_random) | >= 3.7.1 |
## Resources

| Name | Type |
|------|------|
| [google_folder_iam_member.crowdstrike_folder](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/folder_iam_member) | resource |
| [google_organization_iam_custom_role.cspm_asset_viewer](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/organization_iam_custom_role) | resource |
| [google_organization_iam_member.crowdstrike_organization](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/organization_iam_member) | resource |
| [google_organization_iam_member.cspm_custom_role](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/organization_iam_member) | resource |
| [google_project_iam_custom_role.cspm_asset_viewer](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/project_iam_custom_role) | resource |
| [google_project_iam_member.crowdstrike_project](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/project_iam_member) | resource |
| [google_project_iam_member.cspm_custom_role](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/project_iam_member) | resource |
| [google_project_service.asset_inventory_apis](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/project_service) | resource |
| [random_id.custom_role_org_suffix](https://registry.terraform.io/providers/hashicorp/random/latest/docs/resources/id) | resource |
| [random_id.custom_role_project_suffix](https://registry.terraform.io/providers/hashicorp/random/latest/docs/resources/id) | resource |
## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_custom_role_permissions"></a> [custom\_role\_permissions](#input\_custom\_role\_permissions) | Permissions for the CrowdStrike custom IAM role. These are least-privilege permissions not covered by any predefined role. | `list(string)` | <pre>[<br/>  "storage.buckets.getIamPolicy"<br/>]</pre> | no |
| <a name="input_folder_ids"></a> [folder\_ids](#input\_folder\_ids) | List of Google Cloud folders being registered | `list(string)` | `[]` | no |
| <a name="input_google_iam_roles"></a> [google\_iam\_roles](#input\_google\_iam\_roles) | List of Google Cloud IAM roles that will be granted to the wif\_iam\_principal identity for asset inventory access at any registration scope | `list(string)` | <pre>[<br/>  "roles/aiplatform.viewer",<br/>  "roles/alloydb.viewer",<br/>  "roles/apigateway.viewer",<br/>  "roles/apigee.readOnlyAdmin",<br/>  "roles/appengine.appViewer",<br/>  "roles/artifactregistry.reader",<br/>  "roles/backupdr.viewer",<br/>  "roles/bigquery.metadataViewer",<br/>  "roles/binaryauthorization.attestorsViewer",<br/>  "roles/browser",<br/>  "roles/cloudasset.viewer",<br/>  "roles/cloudfunctions.developer",<br/>  "roles/cloudfunctions.viewer",<br/>  "roles/cloudkms.viewer",<br/>  "roles/cloudscheduler.viewer",<br/>  "roles/cloudsql.viewer",<br/>  "roles/cloudtasks.viewer",<br/>  "roles/cloudtranslate.viewer",<br/>  "roles/compute.viewer",<br/>  "roles/container.viewer",<br/>  "roles/datafusion.viewer",<br/>  "roles/dataplex.viewer",<br/>  "roles/dialogflow.reader",<br/>  "roles/essentialcontacts.viewer",<br/>  "roles/eventarc.viewer",<br/>  "roles/firebaseappcheck.viewer",<br/>  "roles/firebaseauth.viewer",<br/>  "roles/firebasedatabase.viewer",<br/>  "roles/firebasehosting.viewer",<br/>  "roles/firebasestorage.viewer",<br/>  "roles/iam.securityReviewer",<br/>  "roles/looker.viewer",<br/>  "roles/monitoring.viewer",<br/>  "roles/notebooks.viewer",<br/>  "roles/osconfig.viewer",<br/>  "roles/recommender.iamViewer",<br/>  "roles/recommender.iampolicychangeriskViewer",<br/>  "roles/secretmanager.viewer",<br/>  "roles/securitycenter.adminViewer",<br/>  "roles/storage.bucketViewer"<br/>]</pre> | no |
| <a name="input_google_iam_roles_org_level"></a> [google\_iam\_roles\_org\_level](#input\_google\_iam\_roles\_org\_level) | IAM roles bound only for organization registration (not folder or project), in addition to google\_iam\_roles. For org-level resources that are not scanned below the organization; some (e.g. roles/iam.workforcePoolViewer) also fail to apply at folder/project scope. Populated by caf-automation from catalog roles tagged Scope "org". | `list(string)` | <pre>[<br/>  "roles/iam.workforcePoolViewer"<br/>]</pre> | no |
| <a name="input_google_iam_roles_project_level"></a> [google\_iam\_roles\_project\_level](#input\_google\_iam\_roles\_project\_level) | IAM roles bound only for project registration (not organization or folder), in addition to google\_iam\_roles. Empty by default; populated by caf-automation from catalog roles tagged Scope "project". | `list(string)` | `[]` | no |
| <a name="input_manage_wif_project_apis"></a> [manage\_wif\_project\_apis](#input\_manage\_wif\_project\_apis) | Whether to enable the GCP APIs required for asset inventory scanning on wif\_project\_id. Set to false when attaching to a WIF pool created by an earlier registration: that registration already enabled these APIs, and this flow must not require any write access to the WIF/infra project. | `bool` | `true` | no |
| <a name="input_organization_id"></a> [organization\_id](#input\_organization\_id) | The Google Cloud organization being registered | `string` | `null` | no |
| <a name="input_project_ids"></a> [project\_ids](#input\_project\_ids) | List of Google Cloud project IDs for project-level registration | `list(string)` | `[]` | no |
| <a name="input_registration_id"></a> [registration\_id](#input\_registration\_id) | Unique registration ID from CrowdStrike backend. Used as suffix for resources with soft-delete lifecycle (custom roles). | `string` | `""` | no |
| <a name="input_registration_type"></a> [registration\_type](#input\_registration\_type) | The scope of the Google Cloud registration which can be one of the following values: organization, folder, project | `string` | n/a | yes |
| <a name="input_wif_iam_principal"></a> [wif\_iam\_principal](#input\_wif\_iam\_principal) | Google Cloud IAM Principal that identifies CrowdStrike resources | `string` | n/a | yes |
| <a name="input_wif_project_id"></a> [wif\_project\_id](#input\_wif\_project\_id) | Google Cloud Project ID where the CrowdStrike workload identity federation pool resources are deployed | `string` | n/a | yes |
## Outputs

No outputs.
<!-- END_TF_DOCS -->
