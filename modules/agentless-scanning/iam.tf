# =============================================================================
# IAM - Service Accounts, Custom Roles, Viewer Roles
# =============================================================================

locals {
  # IAM condition for scanner resource bindings — restricts Instance/Disk operations to cs-scanning-* only.
  scanner_resource_condition = {
    title       = "restrict-to-crowdstrike-scanner-resources"
    description = "Restrict operations to CrowdStrike agentless scanner resources (cs-scanning-*) only"
    expression = join(" || ", [
      "(resource.type == \"compute.googleapis.com/Instance\" && resource.name.extract(\"cs-scanning-{id}\") != \"\")",
      "(resource.type == \"compute.googleapis.com/Disk\" && resource.name.extract(\"cs-scanning-{id}\") != \"\")",
      "(resource.type != \"compute.googleapis.com/Instance\" && resource.type != \"compute.googleapis.com/Disk\")",
    ])
  }
}

# =============================================================================
# Scanner Service Account (per host project)
# =============================================================================

# Protects SA and custom roles against soft-delete collisions
resource "random_id" "infra_suffix" {
  for_each    = toset(local.host_project_ids)
  byte_length = 4
}

resource "google_service_account" "scanner_sa" {
  for_each = toset(local.host_project_ids)

  project      = each.value
  account_id   = "${local.effective_prefix}csscan-${random_id.infra_suffix[each.value].hex}${local.effective_suffix}"
  display_name = "Agentless Scanner SA"
  description  = "Runs on scanner VM, has GCS read permissions"

  depends_on = [google_project_service.required_apis]
}

# =============================================================================
# DSPM Scanning - Scanner SA GCS Role (per host project)
# =============================================================================

# Protects scanner_gcs_role against 44-day soft-delete collision
resource "random_id" "gcs_role_suffix" {
  for_each    = local.create_gcs_permissions && local.is_project_registration ? toset(local.host_project_ids) : toset([])
  byte_length = 4
}

resource "google_project_iam_custom_role" "scanner_gcs_role" {
  for_each = local.create_gcs_permissions && local.is_project_registration ? toset(local.host_project_ids) : toset([])

  project     = each.value
  role_id     = "${local.scanner_gcs_role.id_prefix}_${local.role_suffix}_${random_id.gcs_role_suffix[each.value].hex}"
  title       = local.scanner_gcs_role.title
  description = local.scanner_gcs_role.description

  permissions = local.scanner_gcs_role.permissions

  depends_on = [google_project_service.required_apis]
}

resource "google_project_iam_member" "scanner_gcs_permissions" {
  for_each = local.create_gcs_permissions && local.is_project_registration ? toset(local.host_project_ids) : toset([])

  project = each.value
  role    = google_project_iam_custom_role.scanner_gcs_role[each.value].id
  member  = "serviceAccount:${google_service_account.scanner_sa[each.value].email}"
}

# =============================================================================
# DSPM Scanning - Scanner SA BigQuery Role (per host project)
# =============================================================================

# Protects scanner_bigquery_role against 44-day soft-delete collision
resource "random_id" "bigquery_role_suffix" {
  for_each    = local.create_bigquery_permissions && local.is_project_registration ? toset(local.host_project_ids) : toset([])
  byte_length = 4
}

resource "google_project_iam_custom_role" "scanner_bigquery_role" {
  for_each = local.create_bigquery_permissions && local.is_project_registration ? toset(local.host_project_ids) : toset([])

  project     = each.value
  role_id     = "${local.scanner_bigquery_role.id_prefix}_${local.role_suffix}_${random_id.bigquery_role_suffix[each.value].hex}"
  title       = local.scanner_bigquery_role.title
  description = local.scanner_bigquery_role.description

  permissions = local.scanner_bigquery_role.permissions

  depends_on = [google_project_service.required_apis]
}

resource "google_project_iam_member" "scanner_bigquery_permissions" {
  for_each = local.create_bigquery_permissions && local.is_project_registration ? toset(local.host_project_ids) : toset([])

  project = each.value
  role    = google_project_iam_custom_role.scanner_bigquery_role[each.value].id
  member  = "serviceAccount:${google_service_account.scanner_sa[each.value].email}"
}

# =============================================================================
# DSPM Scanning - Scanner SA Bigtable Role (per host project)
# =============================================================================

# Protects scanner_bigtable_role against 44-day soft-delete collision
resource "random_id" "bigtable_role_suffix" {
  for_each    = local.create_bigtable_permissions && local.is_project_registration ? toset(local.host_project_ids) : toset([])
  byte_length = 4
}

resource "google_project_iam_custom_role" "scanner_bigtable_role" {
  for_each = local.create_bigtable_permissions && local.is_project_registration ? toset(local.host_project_ids) : toset([])

  project     = each.value
  role_id     = "${local.scanner_bigtable_role.id_prefix}_${local.role_suffix}_${random_id.bigtable_role_suffix[each.value].hex}"
  title       = local.scanner_bigtable_role.title
  description = local.scanner_bigtable_role.description

  permissions = local.scanner_bigtable_role.permissions

  depends_on = [google_project_service.required_apis]
}

resource "google_project_iam_member" "scanner_bigtable_permissions" {
  for_each = local.create_bigtable_permissions && local.is_project_registration ? toset(local.host_project_ids) : toset([])

  project = each.value
  role    = google_project_iam_custom_role.scanner_bigtable_role[each.value].id
  member  = "serviceAccount:${google_service_account.scanner_sa[each.value].email}"
}

# =============================================================================
# WIF Principal - DSPM Bigtable App Profile Role (project registrations)
# =============================================================================
# In project registration mode, the host project is also a scan target.

resource "random_id" "bigtable_app_profile_role_suffix" {
  for_each    = local.create_bigtable_permissions && local.is_project_registration ? toset(local.host_project_ids) : toset([])
  byte_length = 4
}

resource "google_project_iam_custom_role" "bigtable_app_profile_role" {
  for_each = local.create_bigtable_permissions && local.is_project_registration ? toset(local.host_project_ids) : toset([])

  project     = each.value
  role_id     = "${local.bigtable_app_profile_role.id_prefix}_${local.role_suffix}_${random_id.bigtable_app_profile_role_suffix[each.value].hex}"
  title       = local.bigtable_app_profile_role.title
  description = local.bigtable_app_profile_role.description

  permissions = local.bigtable_app_profile_role.permissions

  depends_on = [google_project_service.required_apis]
}

resource "google_project_iam_member" "bigtable_app_profile_permissions" {
  for_each = local.create_bigtable_permissions && local.is_project_registration ? toset(local.host_project_ids) : toset([])

  project = each.value
  role    = google_project_iam_custom_role.bigtable_app_profile_role[each.value].id
  member  = local.agentless_wif_principal

  condition {
    title       = local.bigtable_app_profile_condition.title
    description = local.bigtable_app_profile_condition.description
    expression  = local.bigtable_app_profile_condition.expression
  }
}

# =============================================================================
# DSPM Scanning - Scanner SA Disk Role (per host project)
# =============================================================================

resource "random_id" "dspm_disk_role_suffix" {
  for_each    = local.create_dspm_disk_permissions ? toset(local.host_project_ids) : toset([])
  byte_length = 4
}

resource "google_project_iam_custom_role" "scanner_dspm_disk_role" {
  for_each = local.create_dspm_disk_permissions ? toset(local.host_project_ids) : toset([])

  project     = each.value
  role_id     = "DSPMScannerDisk_${local.role_suffix}_${random_id.dspm_disk_role_suffix[each.value].hex}"
  title       = "DSPM Scanner Disk"
  description = "Disk attach/detach/read permissions for DSPM scanning"

  permissions = local.scanner_disk_permissions

  depends_on = [google_project_service.required_apis]
}

resource "google_project_iam_member" "scanner_dspm_disk_permissions" {
  for_each = local.create_dspm_disk_permissions ? toset(local.host_project_ids) : toset([])

  project = each.value
  role    = google_project_iam_custom_role.scanner_dspm_disk_role[each.value].id
  member  = "serviceAccount:${google_service_account.scanner_sa[each.value].email}"

  condition {
    title       = local.scanner_resource_condition.title
    description = local.scanner_resource_condition.description
    expression  = local.scanner_resource_condition.expression
  }
}

# =============================================================================
# Vulnerability Scanning - Scanner SA Disk Role (per host project)
# =============================================================================

resource "random_id" "vulnerability_disk_role_suffix" {
  for_each    = var.enable_vulnerability_scanning ? toset(local.host_project_ids) : toset([])
  byte_length = 4
}

resource "google_project_iam_custom_role" "scanner_vulnerability_disk_role" {
  for_each = var.enable_vulnerability_scanning ? toset(local.host_project_ids) : toset([])

  project     = each.value
  role_id     = "VulnScannerDisk_${local.role_suffix}_${random_id.vulnerability_disk_role_suffix[each.value].hex}"
  title       = "Vulnerability Scanner Disk"
  description = "Disk attach/detach/read permissions for vulnerability scanning"

  permissions = local.scanner_disk_permissions

  depends_on = [google_project_service.required_apis]
}

resource "google_project_iam_member" "scanner_vulnerability_disk_permissions" {
  for_each = var.enable_vulnerability_scanning ? toset(local.host_project_ids) : toset([])

  project = each.value
  role    = google_project_iam_custom_role.scanner_vulnerability_disk_role[each.value].id
  member  = "serviceAccount:${google_service_account.scanner_sa[each.value].email}"

  condition {
    title       = local.scanner_resource_condition.title
    description = local.scanner_resource_condition.description
    expression  = local.scanner_resource_condition.expression
  }
}

# =============================================================================
# WIF Principal - Compute Manager Custom Role (per host project)
# =============================================================================

resource "google_project_iam_custom_role" "wif_compute_role" {
  for_each = toset(local.host_project_ids)

  project     = each.value
  role_id     = "AgentlessComputeMgr_${local.role_suffix}_${random_id.infra_suffix[each.value].hex}"
  title       = "Agentless Scanning Compute Manager"
  description = "Minimal compute permissions for scanner VM lifecycle"

  permissions = [
    "compute.instances.create",
    "compute.instances.delete",
    "compute.instances.setMetadata",
    "compute.instances.setServiceAccount",
    "compute.instances.setLabels",
    "compute.instances.start",
    "compute.disks.create",
    "compute.disks.delete",
    "compute.disks.setLabels",
    "compute.disks.use",
    "compute.images.useReadOnly",
    "compute.zoneOperations.get",
    "compute.instances.getSerialPortOutput",
  ]

  depends_on = [google_project_service.required_apis]
}

# IAM Condition restricts mutations to CrowdStrike scanner resources only
resource "google_project_iam_member" "wif_compute" {
  for_each = toset(local.host_project_ids)

  project = each.value
  role    = google_project_iam_custom_role.wif_compute_role[each.value].id
  member  = local.agentless_wif_principal

  condition {
    title       = local.scanner_resource_condition.title
    description = local.scanner_resource_condition.description
    expression  = local.scanner_resource_condition.expression
  }
}

# WIF principal can use scanner SA (attach to VMs)
resource "google_service_account_iam_member" "wif_can_use_scanner_sa" {
  for_each = toset(local.host_project_ids)

  service_account_id = google_service_account.scanner_sa[each.value].id
  role               = "roles/iam.serviceAccountUser"
  member             = local.agentless_wif_principal
}

# Scanner SA can use itself (required to modify the instance it runs on)
resource "google_service_account_iam_member" "scanner_sa_self_use" {
  for_each = toset(local.host_project_ids)

  service_account_id = google_service_account.scanner_sa[each.value].id
  role               = "roles/iam.serviceAccountUser"
  member             = "serviceAccount:${google_service_account.scanner_sa[each.value].email}"
}

# =============================================================================
# WIF Principal - Vulnerability Scanning Target Role (project registrations)
# =============================================================================
# In project registration mode, the host project is also a scan target (has VMs).
# Org/folder modes don't need this — their org/folder-level binding in
# cross_targets.tf already covers the host project.

resource "random_id" "vulnerability_wif_host_role_suffix" {
  for_each    = var.enable_vulnerability_scanning && local.is_project_registration ? toset(local.host_project_ids) : toset([])
  byte_length = 4
}

resource "google_project_iam_custom_role" "wif_vulnerability_target_role" {
  for_each = var.enable_vulnerability_scanning && local.is_project_registration ? toset(local.host_project_ids) : toset([])

  project     = each.value
  role_id     = "${local.vulnerability_wif_target_role.id_prefix}_${local.role_suffix}_${random_id.vulnerability_wif_host_role_suffix[each.value].hex}"
  title       = local.vulnerability_wif_target_role.title
  description = local.vulnerability_wif_target_role.description

  permissions = local.vulnerability_wif_target_role.permissions

  depends_on = [google_project_service.required_apis]
}

resource "google_project_iam_member" "wif_vulnerability_target_permissions" {
  for_each = var.enable_vulnerability_scanning && local.is_project_registration ? toset(local.host_project_ids) : toset([])

  project = each.value
  role    = google_project_iam_custom_role.wif_vulnerability_target_role[each.value].id
  member  = local.agentless_wif_principal

  condition {
    title       = local.snapshot_scanning_condition.title
    description = local.snapshot_scanning_condition.description
    expression  = local.snapshot_scanning_condition.expression
  }
}

# =============================================================================
# WIF Principal - DSPM Scanning Target Role (project registrations)
# =============================================================================
# In project registration mode, the host project is also a scan target (has VMs).
# Org/folder modes don't need this — their org/folder-level binding in
# cross_targets.tf already covers the host project.

resource "random_id" "dspm_gce_vm_wif_host_role_suffix" {
  for_each    = local.create_dspm_disk_permissions && local.is_project_registration ? toset(local.host_project_ids) : toset([])
  byte_length = 4
}

resource "google_project_iam_custom_role" "wif_dspm_gce_vm_target_role" {
  for_each = local.create_dspm_disk_permissions && local.is_project_registration ? toset(local.host_project_ids) : toset([])

  project     = each.value
  role_id     = "${local.dspm_gce_vm_wif_target_role.id_prefix}_${local.role_suffix}_${random_id.dspm_gce_vm_wif_host_role_suffix[each.value].hex}"
  title       = local.dspm_gce_vm_wif_target_role.title
  description = local.dspm_gce_vm_wif_target_role.description

  permissions = local.dspm_gce_vm_wif_target_role.permissions

  depends_on = [google_project_service.required_apis]
}

resource "google_project_iam_member" "wif_dspm_gce_vm_target_permissions" {
  for_each = local.create_dspm_disk_permissions && local.is_project_registration ? toset(local.host_project_ids) : toset([])

  project = each.value
  role    = google_project_iam_custom_role.wif_dspm_gce_vm_target_role[each.value].id
  member  = local.agentless_wif_principal

  condition {
    title       = local.snapshot_scanning_condition.title
    description = local.snapshot_scanning_condition.description
    expression  = local.snapshot_scanning_condition.expression
  }
}

# =============================================================================
# WIF Principal - DSPM Cloud SQL Host Role (per host project)
# =============================================================================

resource "random_id" "cloudsql_host_role_suffix" {
  for_each    = local.create_cloudsql_permissions ? toset(local.host_project_ids) : toset([])
  byte_length = 4
}

resource "google_project_iam_custom_role" "cloudsql_host_role" {
  for_each = local.create_cloudsql_permissions ? toset(local.host_project_ids) : toset([])

  project     = each.value
  role_id     = "DSPMCloudSQLHost_${local.role_suffix}_${random_id.cloudsql_host_role_suffix[each.value].hex}"
  title       = "DSPM Cloud SQL Host"
  description = "Create, restore into and delete Cloud SQL scanning copies in the host project"

  permissions = [
    "cloudsql.instances.create",
    "cloudsql.instances.get",
    "cloudsql.instances.list",
    "cloudsql.instances.delete",
    "cloudsql.instances.restoreBackup",
    "cloudsql.users.list",
    "cloudsql.users.create",
    "cloudsql.users.update",
  ]

  depends_on = [google_project_service.required_apis]
}

# IAM Condition restricts instance operations to CrowdStrike scanning copies (cs-scanning-*) only:
# instances.get, delete and restoreBackup are checked on the Instance. Other resource types pass, because
# instances.create and instances.list are checked on the project and IAM conditions do not apply to cloudsql.users.*.
resource "google_project_iam_member" "cloudsql_host_permissions" {
  for_each = local.create_cloudsql_permissions ? toset(local.host_project_ids) : toset([])

  project = each.value
  role    = google_project_iam_custom_role.cloudsql_host_role[each.value].id
  member  = local.agentless_wif_principal

  condition {
    title       = "restrict-to-crowdstrike-cloudsql-copies"
    description = "Restrict Cloud SQL instance mutations to cs-scanning-* copies"
    expression = join(" || ", [
      "(resource.type == \"sqladmin.googleapis.com/Instance\" && resource.name.extract(\"cs-scanning-{id}\") != \"\")",
      "(resource.type != \"sqladmin.googleapis.com/Instance\")",
    ])
  }
}

# =============================================================================
# WIF Principal - DSPM Cloud SQL Target Roles (project registrations)
# =============================================================================
# In project registration mode, the host project is also a scan target.

resource "random_id" "cloudsql_target_role_suffix" {
  for_each    = local.create_cloudsql_permissions && local.is_project_registration ? toset(local.host_project_ids) : toset([])
  byte_length = 4
}

resource "google_project_iam_custom_role" "cloudsql_target_role" {
  for_each = local.create_cloudsql_permissions && local.is_project_registration ? toset(local.host_project_ids) : toset([])

  project     = each.value
  role_id     = "${local.cloudsql_target_role.id_prefix}_${local.role_suffix}_${random_id.cloudsql_target_role_suffix[each.value].hex}"
  title       = local.cloudsql_target_role.title
  description = local.cloudsql_target_role.description

  permissions = local.cloudsql_target_role.permissions

  depends_on = [google_project_service.required_apis]
}

resource "google_project_iam_member" "cloudsql_target_permissions" {
  for_each = local.create_cloudsql_permissions && local.is_project_registration ? toset(local.host_project_ids) : toset([])

  project = each.value
  role    = google_project_iam_custom_role.cloudsql_target_role[each.value].id
  member  = local.agentless_wif_principal
}

resource "random_id" "cloudsql_clone_role_suffix" {
  for_each    = local.create_cloudsql_permissions && local.is_project_registration ? toset(local.host_project_ids) : toset([])
  byte_length = 4
}

resource "google_project_iam_custom_role" "cloudsql_clone_role" {
  for_each = local.create_cloudsql_permissions && local.is_project_registration ? toset(local.host_project_ids) : toset([])

  project     = each.value
  role_id     = "${local.cloudsql_clone_role.id_prefix}_${local.role_suffix}_${random_id.cloudsql_clone_role_suffix[each.value].hex}"
  title       = local.cloudsql_clone_role.title
  description = local.cloudsql_clone_role.description

  permissions = local.cloudsql_clone_role.permissions

  depends_on = [google_project_service.required_apis]
}

resource "google_project_iam_member" "cloudsql_clone_permissions" {
  for_each = local.create_cloudsql_permissions && local.is_project_registration ? toset(local.host_project_ids) : toset([])

  project = each.value
  role    = google_project_iam_custom_role.cloudsql_clone_role[each.value].id
  member  = local.agentless_wif_principal

  condition {
    title       = local.cloudsql_clone_condition.title
    description = local.cloudsql_clone_condition.description
    expression  = local.cloudsql_clone_condition.expression
  }
}

# =============================================================================
# WIF Principal - Viewer Roles (Read-Only Ops & Debug)
# =============================================================================

# Project registration: viewer roles on ALL registered projects
resource "google_project_iam_member" "wif_viewer_roles" {
  for_each = local.is_project_registration ? { for pair in setproduct(var.project_ids, tolist(setunion(local.viewer_roles, local.viewer_roles_project_only))) :
    "${pair[0]}/${pair[1]}" => { project = pair[0], role = pair[1] }
  } : {}

  project = each.value.project
  role    = each.value.role
  member  = local.agentless_wif_principal
}

# Folder/Org mode: project-only roles bound on the host project
resource "google_project_iam_member" "wif_viewer_roles_project_only" {
  for_each = !local.is_project_registration ? local.viewer_roles_project_only : toset([])

  project = var.host_project_id
  role    = each.value
  member  = local.agentless_wif_principal
}

# Folder mode: viewer roles at folder level (inherits to all child projects)
resource "google_folder_iam_member" "wif_viewer_roles" {
  for_each = local.is_folder_registration ? { for pair in setproduct(var.folder_ids, local.viewer_roles) :
    "${pair[0]}/${pair[1]}" => { folder = pair[0], role = pair[1] }
  } : {}

  folder = "folders/${each.value.folder}"
  role   = each.value.role
  member = local.agentless_wif_principal
}

# Org mode: viewer roles at org level (inherits to all projects)
resource "google_organization_iam_member" "wif_viewer_roles" {
  for_each = local.is_org_registration ? local.viewer_roles : toset([])

  org_id = var.organization_id
  role   = each.value
  member = local.agentless_wif_principal
}
