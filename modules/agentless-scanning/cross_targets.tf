# =============================================================================
# Cross-Project Target Resources (cross mode only)
# =============================================================================

# =============================================================================
# DSPM: Org mode - single org-level GCS custom role + binding
# =============================================================================

# Protects org-level target role against 44-day soft-delete collision
resource "random_id" "target_gcs_role_org_suffix" {
  count       = local.create_gcs_permissions && local.is_org_registration ? 1 : 0
  byte_length = 4
}

resource "google_organization_iam_custom_role" "target_scanner_gcs_role" {
  count = local.create_gcs_permissions && local.is_org_registration ? 1 : 0

  org_id      = var.organization_id
  role_id     = "${local.scanner_gcs_role.id_prefix}_${local.role_suffix}_${random_id.target_gcs_role_org_suffix[0].hex}"
  title       = local.scanner_gcs_role.title
  description = local.scanner_gcs_role.description

  permissions = local.scanner_gcs_role.permissions
}

resource "google_organization_iam_member" "target_scanner_gcs_permissions" {
  count = local.create_gcs_permissions && local.is_org_registration ? 1 : 0

  org_id = var.organization_id
  role   = google_organization_iam_custom_role.target_scanner_gcs_role[0].id
  member = "serviceAccount:${google_service_account.scanner_sa[var.host_project_id].email}"
}

# =============================================================================
# DSPM: Multi-project (standalone cross) mode - per-target-project GCS role + binding
# =============================================================================

# Protects per-target-project role against 44-day soft-delete collision
resource "random_id" "target_gcs_role_suffix" {
  for_each    = local.create_gcs_permissions ? toset(local.cross_target_ids) : toset([])
  byte_length = 4
}

resource "google_project_iam_custom_role" "target_scanner_gcs_role" {
  for_each = local.create_gcs_permissions ? toset(local.cross_target_ids) : toset([])

  project     = each.value
  role_id     = "${local.scanner_gcs_role.id_prefix}_${local.role_suffix}_${random_id.target_gcs_role_suffix[each.value].hex}"
  title       = local.scanner_gcs_role.title
  description = local.scanner_gcs_role.description

  permissions = local.scanner_gcs_role.permissions
}

resource "google_project_iam_member" "target_scanner_gcs_permissions" {
  for_each = local.create_gcs_permissions ? toset(local.cross_target_ids) : toset([])

  project = each.value
  role    = google_project_iam_custom_role.target_scanner_gcs_role[each.value].id
  member  = "serviceAccount:${google_service_account.scanner_sa[var.host_project_id].email}"
}

# =============================================================================
# DSPM: Folder + cross + org-level role - single org role bound at folder level
# =============================================================================

resource "random_id" "folder_org_role_suffix" {
  count       = local.create_gcs_permissions && local.is_folder_registration ? 1 : 0
  byte_length = 4
}

resource "google_organization_iam_custom_role" "folder_scanner_gcs_role" {
  count = local.create_gcs_permissions && local.is_folder_registration ? 1 : 0

  org_id      = var.folder_org_id
  role_id     = "${local.scanner_gcs_role.id_prefix}_${local.role_suffix}_${random_id.folder_org_role_suffix[0].hex}"
  title       = local.scanner_gcs_role.title
  description = local.scanner_gcs_role.description

  permissions = local.scanner_gcs_role.permissions
}

resource "google_folder_iam_member" "folder_scanner_gcs_permissions" {
  for_each = local.create_gcs_permissions && local.is_folder_registration ? toset(var.folder_ids) : toset([])

  folder = "folders/${each.value}"
  role   = google_organization_iam_custom_role.folder_scanner_gcs_role[0].id
  member = "serviceAccount:${google_service_account.scanner_sa[var.host_project_id].email}"
}

# =============================================================================
# DSPM: Org mode - single org-level BigQuery custom role + binding
# =============================================================================

# Protects org-level target role against 44-day soft-delete collision
resource "random_id" "target_bigquery_role_org_suffix" {
  count       = local.create_bigquery_permissions && local.is_org_registration ? 1 : 0
  byte_length = 4
}

resource "google_organization_iam_custom_role" "target_scanner_bigquery_role" {
  count = local.create_bigquery_permissions && local.is_org_registration ? 1 : 0

  org_id      = var.organization_id
  role_id     = "${local.scanner_bigquery_role.id_prefix}_${local.role_suffix}_${random_id.target_bigquery_role_org_suffix[0].hex}"
  title       = local.scanner_bigquery_role.title
  description = local.scanner_bigquery_role.description

  permissions = local.scanner_bigquery_role.permissions
}

resource "google_organization_iam_member" "target_scanner_bigquery_permissions" {
  count = local.create_bigquery_permissions && local.is_org_registration ? 1 : 0

  org_id = var.organization_id
  role   = google_organization_iam_custom_role.target_scanner_bigquery_role[0].id
  member = "serviceAccount:${google_service_account.scanner_sa[var.host_project_id].email}"
}

# =============================================================================
# DSPM: Multi-project (standalone cross) mode - per-target-project BigQuery role + binding
# =============================================================================

# Protects per-target-project role against 44-day soft-delete collision
resource "random_id" "target_bigquery_role_suffix" {
  for_each    = local.create_bigquery_permissions ? toset(local.cross_target_ids) : toset([])
  byte_length = 4
}

resource "google_project_iam_custom_role" "target_scanner_bigquery_role" {
  for_each = local.create_bigquery_permissions ? toset(local.cross_target_ids) : toset([])

  project     = each.value
  role_id     = "${local.scanner_bigquery_role.id_prefix}_${local.role_suffix}_${random_id.target_bigquery_role_suffix[each.value].hex}"
  title       = local.scanner_bigquery_role.title
  description = local.scanner_bigquery_role.description

  permissions = local.scanner_bigquery_role.permissions
}

resource "google_project_iam_member" "target_scanner_bigquery_permissions" {
  for_each = local.create_bigquery_permissions ? toset(local.cross_target_ids) : toset([])

  project = each.value
  role    = google_project_iam_custom_role.target_scanner_bigquery_role[each.value].id
  member  = "serviceAccount:${google_service_account.scanner_sa[var.host_project_id].email}"
}

# =============================================================================
# DSPM: Folder + cross + org-level BigQuery role - single org role bound at folder level
# =============================================================================

resource "random_id" "folder_bigquery_org_role_suffix" {
  count       = local.create_bigquery_permissions && local.is_folder_registration ? 1 : 0
  byte_length = 4
}

resource "google_organization_iam_custom_role" "folder_scanner_bigquery_role" {
  count = local.create_bigquery_permissions && local.is_folder_registration ? 1 : 0

  org_id      = var.folder_org_id
  role_id     = "${local.scanner_bigquery_role.id_prefix}_${local.role_suffix}_${random_id.folder_bigquery_org_role_suffix[0].hex}"
  title       = local.scanner_bigquery_role.title
  description = local.scanner_bigquery_role.description

  permissions = local.scanner_bigquery_role.permissions
}

resource "google_folder_iam_member" "folder_scanner_bigquery_permissions" {
  for_each = local.create_bigquery_permissions && local.is_folder_registration ? toset(var.folder_ids) : toset([])

  folder = "folders/${each.value}"
  role   = google_organization_iam_custom_role.folder_scanner_bigquery_role[0].id
  member = "serviceAccount:${google_service_account.scanner_sa[var.host_project_id].email}"
}

# =============================================================================
# DSPM: Org mode - single org-level Bigtable custom role + binding
# =============================================================================

# Protects org-level target role against 44-day soft-delete collision
resource "random_id" "target_bigtable_role_org_suffix" {
  count       = local.create_bigtable_permissions && local.is_org_registration ? 1 : 0
  byte_length = 4
}

resource "google_organization_iam_custom_role" "target_scanner_bigtable_role" {
  count = local.create_bigtable_permissions && local.is_org_registration ? 1 : 0

  org_id      = var.organization_id
  role_id     = "${local.scanner_bigtable_role.id_prefix}_${local.role_suffix}_${random_id.target_bigtable_role_org_suffix[0].hex}"
  title       = local.scanner_bigtable_role.title
  description = local.scanner_bigtable_role.description

  permissions = local.scanner_bigtable_role.permissions
}

resource "google_organization_iam_member" "target_scanner_bigtable_permissions" {
  count = local.create_bigtable_permissions && local.is_org_registration ? 1 : 0

  org_id = var.organization_id
  role   = google_organization_iam_custom_role.target_scanner_bigtable_role[0].id
  member = "serviceAccount:${google_service_account.scanner_sa[var.host_project_id].email}"
}

# =============================================================================
# DSPM: Multi-project (standalone cross) mode - per-target-project Bigtable role + binding
# =============================================================================

# Protects per-target-project role against 44-day soft-delete collision
resource "random_id" "target_bigtable_role_suffix" {
  for_each    = local.create_bigtable_permissions ? toset(local.cross_target_ids) : toset([])
  byte_length = 4
}

resource "google_project_iam_custom_role" "target_scanner_bigtable_role" {
  for_each = local.create_bigtable_permissions ? toset(local.cross_target_ids) : toset([])

  project     = each.value
  role_id     = "${local.scanner_bigtable_role.id_prefix}_${local.role_suffix}_${random_id.target_bigtable_role_suffix[each.value].hex}"
  title       = local.scanner_bigtable_role.title
  description = local.scanner_bigtable_role.description

  permissions = local.scanner_bigtable_role.permissions
}

resource "google_project_iam_member" "target_scanner_bigtable_permissions" {
  for_each = local.create_bigtable_permissions ? toset(local.cross_target_ids) : toset([])

  project = each.value
  role    = google_project_iam_custom_role.target_scanner_bigtable_role[each.value].id
  member  = "serviceAccount:${google_service_account.scanner_sa[var.host_project_id].email}"
}

# =============================================================================
# DSPM: Folder + cross + org-level Bigtable role - single org role bound at folder level
# =============================================================================

resource "random_id" "folder_bigtable_org_role_suffix" {
  count       = local.create_bigtable_permissions && local.is_folder_registration ? 1 : 0
  byte_length = 4
}

resource "google_organization_iam_custom_role" "folder_scanner_bigtable_role" {
  count = local.create_bigtable_permissions && local.is_folder_registration ? 1 : 0

  org_id      = var.folder_org_id
  role_id     = "${local.scanner_bigtable_role.id_prefix}_${local.role_suffix}_${random_id.folder_bigtable_org_role_suffix[0].hex}"
  title       = local.scanner_bigtable_role.title
  description = local.scanner_bigtable_role.description

  permissions = local.scanner_bigtable_role.permissions
}

resource "google_folder_iam_member" "folder_scanner_bigtable_permissions" {
  for_each = local.create_bigtable_permissions && local.is_folder_registration ? toset(var.folder_ids) : toset([])

  folder = "folders/${each.value}"
  role   = google_organization_iam_custom_role.folder_scanner_bigtable_role[0].id
  member = "serviceAccount:${google_service_account.scanner_sa[var.host_project_id].email}"
}

# =============================================================================
# DSPM: Org mode - org-level Bigtable app profile role + WIF binding
# =============================================================================

resource "random_id" "target_bigtable_app_profile_role_org_suffix" {
  count       = local.create_bigtable_permissions && local.is_org_registration ? 1 : 0
  byte_length = 4
}

resource "google_organization_iam_custom_role" "target_bigtable_app_profile_role" {
  count = local.create_bigtable_permissions && local.is_org_registration ? 1 : 0

  org_id      = var.organization_id
  role_id     = "${local.bigtable_app_profile_role.id_prefix}_${local.role_suffix}_${random_id.target_bigtable_app_profile_role_org_suffix[0].hex}"
  title       = local.bigtable_app_profile_role.title
  description = local.bigtable_app_profile_role.description

  permissions = local.bigtable_app_profile_role.permissions
}

resource "google_organization_iam_member" "target_bigtable_app_profile_permissions" {
  count = local.create_bigtable_permissions && local.is_org_registration ? 1 : 0

  org_id = var.organization_id
  role   = google_organization_iam_custom_role.target_bigtable_app_profile_role[0].id
  member = local.agentless_wif_principal

  condition {
    title       = local.bigtable_app_profile_condition.title
    description = local.bigtable_app_profile_condition.description
    expression  = local.bigtable_app_profile_condition.expression
  }
}

# =============================================================================
# DSPM: Multi-project (standalone cross) mode - per-target-project Bigtable app profile role + WIF binding
# =============================================================================

resource "random_id" "target_bigtable_app_profile_role_suffix" {
  for_each    = local.create_bigtable_permissions ? toset(local.cross_target_ids) : toset([])
  byte_length = 4
}

resource "google_project_iam_custom_role" "target_bigtable_app_profile_role" {
  for_each = local.create_bigtable_permissions ? toset(local.cross_target_ids) : toset([])

  project     = each.value
  role_id     = "${local.bigtable_app_profile_role.id_prefix}_${local.role_suffix}_${random_id.target_bigtable_app_profile_role_suffix[each.value].hex}"
  title       = local.bigtable_app_profile_role.title
  description = local.bigtable_app_profile_role.description

  permissions = local.bigtable_app_profile_role.permissions
}

resource "google_project_iam_member" "target_bigtable_app_profile_permissions" {
  for_each = local.create_bigtable_permissions ? toset(local.cross_target_ids) : toset([])

  project = each.value
  role    = google_project_iam_custom_role.target_bigtable_app_profile_role[each.value].id
  member  = local.agentless_wif_principal

  condition {
    title       = local.bigtable_app_profile_condition.title
    description = local.bigtable_app_profile_condition.description
    expression  = local.bigtable_app_profile_condition.expression
  }
}

# =============================================================================
# DSPM: Folder + cross + org-level Bigtable app profile role - org role bound at folder level
# =============================================================================

resource "random_id" "folder_bigtable_app_profile_org_role_suffix" {
  count       = local.create_bigtable_permissions && local.is_folder_registration ? 1 : 0
  byte_length = 4
}

resource "google_organization_iam_custom_role" "folder_bigtable_app_profile_role" {
  count = local.create_bigtable_permissions && local.is_folder_registration ? 1 : 0

  org_id      = var.folder_org_id
  role_id     = "${local.bigtable_app_profile_role.id_prefix}_${local.role_suffix}_${random_id.folder_bigtable_app_profile_org_role_suffix[0].hex}"
  title       = local.bigtable_app_profile_role.title
  description = local.bigtable_app_profile_role.description

  permissions = local.bigtable_app_profile_role.permissions
}

resource "google_folder_iam_member" "folder_bigtable_app_profile_permissions" {
  for_each = local.create_bigtable_permissions && local.is_folder_registration ? toset(var.folder_ids) : toset([])

  folder = "folders/${each.value}"
  role   = google_organization_iam_custom_role.folder_bigtable_app_profile_role[0].id
  member = local.agentless_wif_principal

  condition {
    title       = local.bigtable_app_profile_condition.title
    description = local.bigtable_app_profile_condition.description
    expression  = local.bigtable_app_profile_condition.expression
  }
}

# =============================================================================
# DSPM: Org mode - org-level Cloud SQL target and clone roles + bindings
# =============================================================================

resource "random_id" "target_cloudsql_target_role_org_suffix" {
  count       = local.create_cloudsql_permissions && local.is_org_registration ? 1 : 0
  byte_length = 4
}

resource "google_organization_iam_custom_role" "target_cloudsql_target_role" {
  count = local.create_cloudsql_permissions && local.is_org_registration ? 1 : 0

  org_id      = var.organization_id
  role_id     = "${local.cloudsql_target_role.id_prefix}_${local.role_suffix}_${random_id.target_cloudsql_target_role_org_suffix[0].hex}"
  title       = local.cloudsql_target_role.title
  description = local.cloudsql_target_role.description

  permissions = local.cloudsql_target_role.permissions
}

resource "google_organization_iam_member" "target_cloudsql_target_permissions" {
  count = local.create_cloudsql_permissions && local.is_org_registration ? 1 : 0

  org_id = var.organization_id
  role   = google_organization_iam_custom_role.target_cloudsql_target_role[0].id
  member = local.agentless_wif_principal
}

resource "random_id" "target_cloudsql_clone_role_org_suffix" {
  count       = local.create_cloudsql_permissions && local.is_org_registration ? 1 : 0
  byte_length = 4
}

resource "google_organization_iam_custom_role" "target_cloudsql_clone_role" {
  count = local.create_cloudsql_permissions && local.is_org_registration ? 1 : 0

  org_id      = var.organization_id
  role_id     = "${local.cloudsql_clone_role.id_prefix}_${local.role_suffix}_${random_id.target_cloudsql_clone_role_org_suffix[0].hex}"
  title       = local.cloudsql_clone_role.title
  description = local.cloudsql_clone_role.description

  permissions = local.cloudsql_clone_role.permissions
}

resource "google_organization_iam_member" "target_cloudsql_clone_permissions" {
  count = local.create_cloudsql_permissions && local.is_org_registration ? 1 : 0

  org_id = var.organization_id
  role   = google_organization_iam_custom_role.target_cloudsql_clone_role[0].id
  member = local.agentless_wif_principal

  condition {
    title       = local.cloudsql_clone_condition.title
    description = local.cloudsql_clone_condition.description
    expression  = local.cloudsql_clone_condition.expression
  }
}

# =============================================================================
# DSPM: Multi-project (standalone cross) mode - per-target-project Cloud SQL target and clone roles + bindings
# =============================================================================

resource "random_id" "target_cloudsql_target_role_suffix" {
  for_each    = local.create_cloudsql_permissions ? toset(local.cross_target_ids) : toset([])
  byte_length = 4
}

resource "google_project_iam_custom_role" "target_cloudsql_target_role" {
  for_each = local.create_cloudsql_permissions ? toset(local.cross_target_ids) : toset([])

  project     = each.value
  role_id     = "${local.cloudsql_target_role.id_prefix}_${local.role_suffix}_${random_id.target_cloudsql_target_role_suffix[each.value].hex}"
  title       = local.cloudsql_target_role.title
  description = local.cloudsql_target_role.description

  permissions = local.cloudsql_target_role.permissions
}

resource "google_project_iam_member" "target_cloudsql_target_permissions" {
  for_each = local.create_cloudsql_permissions ? toset(local.cross_target_ids) : toset([])

  project = each.value
  role    = google_project_iam_custom_role.target_cloudsql_target_role[each.value].id
  member  = local.agentless_wif_principal
}

resource "random_id" "target_cloudsql_clone_role_suffix" {
  for_each    = local.create_cloudsql_permissions ? toset(local.cross_target_ids) : toset([])
  byte_length = 4
}

resource "google_project_iam_custom_role" "target_cloudsql_clone_role" {
  for_each = local.create_cloudsql_permissions ? toset(local.cross_target_ids) : toset([])

  project     = each.value
  role_id     = "${local.cloudsql_clone_role.id_prefix}_${local.role_suffix}_${random_id.target_cloudsql_clone_role_suffix[each.value].hex}"
  title       = local.cloudsql_clone_role.title
  description = local.cloudsql_clone_role.description

  permissions = local.cloudsql_clone_role.permissions
}

resource "google_project_iam_member" "target_cloudsql_clone_permissions" {
  for_each = local.create_cloudsql_permissions ? toset(local.cross_target_ids) : toset([])

  project = each.value
  role    = google_project_iam_custom_role.target_cloudsql_clone_role[each.value].id
  member  = local.agentless_wif_principal

  condition {
    title       = local.cloudsql_clone_condition.title
    description = local.cloudsql_clone_condition.description
    expression  = local.cloudsql_clone_condition.expression
  }
}

# =============================================================================
# DSPM: Folder + cross + org-level Cloud SQL roles - org roles bound at folder level
# =============================================================================

resource "random_id" "folder_cloudsql_target_org_role_suffix" {
  count       = local.create_cloudsql_permissions && local.is_folder_registration ? 1 : 0
  byte_length = 4
}

resource "google_organization_iam_custom_role" "folder_cloudsql_target_role" {
  count = local.create_cloudsql_permissions && local.is_folder_registration ? 1 : 0

  org_id      = var.folder_org_id
  role_id     = "${local.cloudsql_target_role.id_prefix}_${local.role_suffix}_${random_id.folder_cloudsql_target_org_role_suffix[0].hex}"
  title       = local.cloudsql_target_role.title
  description = local.cloudsql_target_role.description

  permissions = local.cloudsql_target_role.permissions
}

resource "google_folder_iam_member" "folder_cloudsql_target_permissions" {
  for_each = local.create_cloudsql_permissions && local.is_folder_registration ? toset(var.folder_ids) : toset([])

  folder = "folders/${each.value}"
  role   = google_organization_iam_custom_role.folder_cloudsql_target_role[0].id
  member = local.agentless_wif_principal
}

resource "random_id" "folder_cloudsql_clone_org_role_suffix" {
  count       = local.create_cloudsql_permissions && local.is_folder_registration ? 1 : 0
  byte_length = 4
}

resource "google_organization_iam_custom_role" "folder_cloudsql_clone_role" {
  count = local.create_cloudsql_permissions && local.is_folder_registration ? 1 : 0

  org_id      = var.folder_org_id
  role_id     = "${local.cloudsql_clone_role.id_prefix}_${local.role_suffix}_${random_id.folder_cloudsql_clone_org_role_suffix[0].hex}"
  title       = local.cloudsql_clone_role.title
  description = local.cloudsql_clone_role.description

  permissions = local.cloudsql_clone_role.permissions
}

resource "google_folder_iam_member" "folder_cloudsql_clone_permissions" {
  for_each = local.create_cloudsql_permissions && local.is_folder_registration ? toset(var.folder_ids) : toset([])

  folder = "folders/${each.value}"
  role   = google_organization_iam_custom_role.folder_cloudsql_clone_role[0].id
  member = local.agentless_wif_principal

  condition {
    title       = local.cloudsql_clone_condition.title
    description = local.cloudsql_clone_condition.description
    expression  = local.cloudsql_clone_condition.expression
  }
}

# =============================================================================
# DSPM Scanning: Org mode - org-level snapshot orchestrator role
# =============================================================================

resource "random_id" "target_dspm_gce_vm_role_org_suffix" {
  count       = local.create_dspm_disk_permissions && local.is_org_registration ? 1 : 0
  byte_length = 4
}

resource "google_organization_iam_custom_role" "target_dspm_gce_vm_snapshot_role" {
  count = local.create_dspm_disk_permissions && local.is_org_registration ? 1 : 0

  org_id      = var.organization_id
  role_id     = "${local.dspm_gce_vm_wif_target_role.id_prefix}_${local.role_suffix}_${random_id.target_dspm_gce_vm_role_org_suffix[0].hex}"
  title       = local.dspm_gce_vm_wif_target_role.title
  description = local.dspm_gce_vm_wif_target_role.description

  permissions = local.dspm_gce_vm_wif_target_role.permissions
}

resource "google_organization_iam_member" "target_dspm_gce_vm_snapshot_permissions" {
  count = local.create_dspm_disk_permissions && local.is_org_registration ? 1 : 0

  org_id = var.organization_id
  role   = google_organization_iam_custom_role.target_dspm_gce_vm_snapshot_role[0].id
  member = local.agentless_wif_principal

  condition {
    title       = local.snapshot_scanning_condition.title
    description = local.snapshot_scanning_condition.description
    expression  = local.snapshot_scanning_condition.expression
  }
}

# =============================================================================
# DSPM Scanning: Multi-project mode - per-target-project snapshot role
# =============================================================================

resource "random_id" "target_dspm_gce_vm_role_suffix" {
  for_each    = local.create_dspm_disk_permissions ? toset(local.cross_target_ids) : toset([])
  byte_length = 4
}

resource "google_project_iam_custom_role" "target_dspm_gce_vm_snapshot_role" {
  for_each = local.create_dspm_disk_permissions ? toset(local.cross_target_ids) : toset([])

  project     = each.value
  role_id     = "${local.dspm_gce_vm_wif_target_role.id_prefix}_${local.role_suffix}_${random_id.target_dspm_gce_vm_role_suffix[each.value].hex}"
  title       = local.dspm_gce_vm_wif_target_role.title
  description = local.dspm_gce_vm_wif_target_role.description

  permissions = local.dspm_gce_vm_wif_target_role.permissions
}

resource "google_project_iam_member" "target_dspm_gce_vm_snapshot_permissions" {
  for_each = local.create_dspm_disk_permissions ? toset(local.cross_target_ids) : toset([])

  project = each.value
  role    = google_project_iam_custom_role.target_dspm_gce_vm_snapshot_role[each.value].id
  member  = local.agentless_wif_principal

  condition {
    title       = local.snapshot_scanning_condition.title
    description = local.snapshot_scanning_condition.description
    expression  = local.snapshot_scanning_condition.expression
  }
}

# =============================================================================
# DSPM Scanning: Folder mode - org-level role bound at folder level
# =============================================================================

resource "random_id" "folder_dspm_gce_vm_role_suffix" {
  count       = local.create_dspm_disk_permissions && local.is_folder_registration ? 1 : 0
  byte_length = 4
}

resource "google_organization_iam_custom_role" "folder_dspm_gce_vm_snapshot_role" {
  count = local.create_dspm_disk_permissions && local.is_folder_registration ? 1 : 0

  org_id      = var.folder_org_id
  role_id     = "${local.dspm_gce_vm_wif_target_role.id_prefix}_${local.role_suffix}_${random_id.folder_dspm_gce_vm_role_suffix[0].hex}"
  title       = local.dspm_gce_vm_wif_target_role.title
  description = local.dspm_gce_vm_wif_target_role.description

  permissions = local.dspm_gce_vm_wif_target_role.permissions
}

resource "google_folder_iam_member" "folder_dspm_gce_vm_snapshot_permissions" {
  for_each = local.create_dspm_disk_permissions && local.is_folder_registration ? toset(var.folder_ids) : toset([])

  folder = "folders/${each.value}"
  role   = google_organization_iam_custom_role.folder_dspm_gce_vm_snapshot_role[0].id
  member = local.agentless_wif_principal

  condition {
    title       = local.snapshot_scanning_condition.title
    description = local.snapshot_scanning_condition.description
    expression  = local.snapshot_scanning_condition.expression
  }
}

# =============================================================================
# Vulnerability Scanning: Org mode - org-level snapshot orchestrator role
# =============================================================================

resource "random_id" "target_vulnerability_role_org_suffix" {
  count       = var.enable_vulnerability_scanning && local.is_org_registration ? 1 : 0
  byte_length = 4
}

resource "google_organization_iam_custom_role" "target_vulnerability_snapshot_role" {
  count = var.enable_vulnerability_scanning && local.is_org_registration ? 1 : 0

  org_id      = var.organization_id
  role_id     = "${local.vulnerability_wif_target_role.id_prefix}_${local.role_suffix}_${random_id.target_vulnerability_role_org_suffix[0].hex}"
  title       = local.vulnerability_wif_target_role.title
  description = local.vulnerability_wif_target_role.description

  permissions = local.vulnerability_wif_target_role.permissions
}

resource "google_organization_iam_member" "target_vulnerability_snapshot_permissions" {
  count = var.enable_vulnerability_scanning && local.is_org_registration ? 1 : 0

  org_id = var.organization_id
  role   = google_organization_iam_custom_role.target_vulnerability_snapshot_role[0].id
  member = local.agentless_wif_principal

  condition {
    title       = local.snapshot_scanning_condition.title
    description = local.snapshot_scanning_condition.description
    expression  = local.snapshot_scanning_condition.expression
  }
}

# =============================================================================
# Vulnerability Scanning: Multi-project mode - per-target-project snapshot role
# =============================================================================

resource "random_id" "target_vulnerability_role_suffix" {
  for_each    = var.enable_vulnerability_scanning ? toset(local.cross_target_ids) : toset([])
  byte_length = 4
}

resource "google_project_iam_custom_role" "target_vulnerability_snapshot_role" {
  for_each = var.enable_vulnerability_scanning ? toset(local.cross_target_ids) : toset([])

  project     = each.value
  role_id     = "${local.vulnerability_wif_target_role.id_prefix}_${local.role_suffix}_${random_id.target_vulnerability_role_suffix[each.value].hex}"
  title       = local.vulnerability_wif_target_role.title
  description = local.vulnerability_wif_target_role.description

  permissions = local.vulnerability_wif_target_role.permissions
}

resource "google_project_iam_member" "target_vulnerability_snapshot_permissions" {
  for_each = var.enable_vulnerability_scanning ? toset(local.cross_target_ids) : toset([])

  project = each.value
  role    = google_project_iam_custom_role.target_vulnerability_snapshot_role[each.value].id
  member  = local.agentless_wif_principal

  condition {
    title       = local.snapshot_scanning_condition.title
    description = local.snapshot_scanning_condition.description
    expression  = local.snapshot_scanning_condition.expression
  }
}

# =============================================================================
# Vulnerability Scanning: Folder mode - org-level role bound at folder level
# =============================================================================

resource "random_id" "folder_vulnerability_role_suffix" {
  count       = var.enable_vulnerability_scanning && local.is_folder_registration ? 1 : 0
  byte_length = 4
}

resource "google_organization_iam_custom_role" "folder_vulnerability_snapshot_role" {
  count = var.enable_vulnerability_scanning && local.is_folder_registration ? 1 : 0

  org_id      = var.folder_org_id
  role_id     = "${local.vulnerability_wif_target_role.id_prefix}_${local.role_suffix}_${random_id.folder_vulnerability_role_suffix[0].hex}"
  title       = local.vulnerability_wif_target_role.title
  description = local.vulnerability_wif_target_role.description

  permissions = local.vulnerability_wif_target_role.permissions
}

resource "google_folder_iam_member" "folder_vulnerability_snapshot_permissions" {
  for_each = var.enable_vulnerability_scanning && local.is_folder_registration ? toset(var.folder_ids) : toset([])

  folder = "folders/${each.value}"
  role   = google_organization_iam_custom_role.folder_vulnerability_snapshot_role[0].id
  member = local.agentless_wif_principal

  condition {
    title       = local.snapshot_scanning_condition.title
    description = local.snapshot_scanning_condition.description
    expression  = local.snapshot_scanning_condition.expression
  }
}
