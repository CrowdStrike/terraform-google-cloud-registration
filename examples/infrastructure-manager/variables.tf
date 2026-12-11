# =============================================================================
# Variables for CrowdStrike GCP CSPM Generic Registration
# =============================================================================
# These variables can be provided via GCP Infrastructure Manager URL parameters
# or deployment configuration.
# =============================================================================

# =============================================================================
# REQUIRED VARIABLES
# =============================================================================

variable "falcon_client_id" {
  type        = string
  sensitive   = true
  description = "Falcon API client ID."
  validation {
    condition     = length(var.falcon_client_id) == 32 && can(regex("^[a-fA-F0-9]+$", var.falcon_client_id))
    error_message = "falcon_client_id must be a 32-character hexadecimal string. Please use the Falcon console to generate a new API key/secret pair with appropriate scopes."
  }
}

variable "falcon_client_secret" {
  type        = string
  sensitive   = true
  description = "Falcon API client secret. If not provided, will be retrieved from Secret Manager."
  default     = null
  validation {
    condition     = var.falcon_client_secret == null ? true : (can(regex("^[a-zA-Z0-9]+$", var.falcon_client_secret)) && length(var.falcon_client_secret) == 40)
    error_message = "falcon_client_secret must be a 40-character hexadecimal string. Please use the Falcon console to generate a new API key/secret pair with appropriate scopes."
  }
}

variable "falcon_client_secret_name" {
  type        = string
  description = "Name of the Secret Manager secret containing the Falcon API client secret"
  default     = "crowdstrike-falcon-client-secret"
}

variable "wif_project_id" {
  type        = string
  description = "Google Cloud Project ID where the CrowdStrike workload identity federation pool resources are deployed. Defaults to infra_project_id if not specified"
  default     = null

  validation {
    condition     = var.wif_project_id == null ? true : (length(var.wif_project_id) >= 6 && length(var.wif_project_id) <= 30 && can(regex("^[a-z][a-z0-9-]*[a-z0-9]$", var.wif_project_id)))
    error_message = "Project ID must be 6-30 characters, start with a lowercase letter, contain only lowercase letters, numbers, and hyphens, and not end with a hyphen."
  }
}

variable "infra_project_id" {
  type        = string
  description = "GCP Project ID where CrowdStrike infrastructure will be created (WIF pools, Pub/Sub topics, etc.)"

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{4,28}[a-z0-9]$", var.infra_project_id))
    error_message = "Project ID must be 6-30 characters, start with lowercase letter, contain only lowercase letters/numbers/hyphens, and not end with hyphen."
  }
}

variable "registration_name" {
  type        = string
  description = "Name for the CrowdStrike GCP registration"
}

variable "registration_type" {
  type        = string
  description = "Type of registration: organization, folder, or project"
  validation {
    condition     = contains(["organization", "folder", "project"], var.registration_type)
    error_message = "Registration type must be one of: organization, folder, project."
  }
}

variable "deployment_method" {
  type        = string
  description = "Deployment method for the CrowdStrike GCP registration"
  default     = "terraform-native"

  validation {
    condition     = contains(["terraform-native", "infrastructure-manager"], var.deployment_method)
    error_message = "Deployment method must be one of: terraform-native, infrastructure-manager."
  }
}

variable "infrastructure_manager_region" {
  type        = string
  description = "The Google Cloud region for Infrastructure Manager. Required when deployment_method is infrastructure-manager"
  default     = "us-central1"

  validation {
    condition     = can(regex("^[a-z]+(-[a-z]+)*[0-9]+$", var.infrastructure_manager_region))
    error_message = "Infrastructure Manager region must be a valid Google Cloud region name (e.g., us-central1, europe-west1, asia-southeast2)."
  }
}

variable "organization_id" {
  type        = string
  description = "GCP Organization ID for organization-level registration"
  default     = null

  validation {
    condition     = var.organization_id == null || can(regex("^[1-9][0-9]*$", var.organization_id))
    error_message = "Organization ID must be a numeric string without leading zeros when provided."
  }
}

variable "folder_ids" {
  type        = list(string)
  description = "List of Google Cloud folders being registered"
  default     = []

  validation {
    condition = alltrue([
      for folder_id in var.folder_ids : can(regex("^[1-9][0-9]*$", folder_id))
    ])
    error_message = "All folder IDs must be numeric strings without leading zeros."
  }
}

variable "project_ids" {
  type        = list(string)
  description = "List of GCP Project IDs to register with CrowdStrike CSPM"
  default     = []

  validation {
    condition = alltrue([
      for project_id in var.project_ids : can(regex("^[a-z][a-z0-9-]{4,28}[a-z0-9]$", project_id))
    ])
    error_message = "All project IDs must be 6-30 characters, start with lowercase letter, contain only lowercase letters/numbers/hyphens, and not end with hyphen."
  }
}

variable "role_arn" {
  type        = string
  description = "AWS IAM Role ARN for CrowdStrike identity federation. Required for AWS-based CS clouds."
  default     = null

  validation {
    condition     = var.role_arn == null || can(regex("^arn:(aws|aws-us-gov):sts::[0-9]{12}:assumed-role/.+", var.role_arn))
    error_message = "Role ARN must be a valid AWS STS assumed role ARN format."
  }
}

variable "service_account_unique_id" {
  type        = string
  description = "Numeric unique ID of CrowdStrike's shared service account. Required when identity_source is gcp-oidc."
  default     = null

  validation {
    condition     = var.service_account_unique_id == null || can(regex("^[0-9]+$", var.service_account_unique_id))
    error_message = "Service account unique ID must be a numeric string."
  }
}

# =============================================================================
# OPTIONAL FEATURES
# =============================================================================

variable "enable_realtime_visibility" {
  type        = bool
  description = "Enable Real Time Visibility & Detection features (requires log ingestion setup)"
  default     = false
}

# =============================================================================
# RESOURCE NAMING & ORGANIZATION
# =============================================================================

variable "resource_prefix" {
  description = "Prefix to be added to all created resource names for identification"
  default     = null
  type        = string

  validation {
    condition     = var.resource_prefix == null ? true : (var.resource_prefix == "" || (can(regex("^[A-Za-z][A-Za-z0-9-]*$", var.resource_prefix)) && length(var.resource_prefix) <= 13))
    error_message = "Resource prefix must start with a letter and contain only letters, numbers, and hyphens, and be 13 characters or less."
  }
}

variable "resource_suffix" {
  type        = string
  description = "Suffix to be added to all created resource names for identification"
  default     = null

  validation {
    condition     = var.resource_suffix == null ? true : (var.resource_suffix == "" || (can(regex("^[A-Za-z0-9-]*[A-Za-z0-9]$", var.resource_suffix)) && length(var.resource_suffix) <= 13))
    error_message = "Resource suffix must end with a letter or number, contain only letters, numbers, and hyphens, and be 13 characters or less."
  }
}

variable "labels" {
  type        = map(string)
  description = "Labels to apply to all created resources"
  default     = {}

  validation {
    condition = alltrue([
      for key, value in var.labels : can(regex("^[a-z][a-z0-9_-]{0,62}$", key))
    ])
    error_message = "Label keys must start with lowercase letter, contain only lowercase letters/numbers/hyphens/underscores, and be 1-63 characters."
  }

  validation {
    condition = alltrue([
      for key, value in var.labels : can(regex("^[a-z0-9_-]{0,63}$", value))
    ])
    error_message = "Label values must contain only lowercase letters/numbers/hyphens/underscores, and be 0-63 characters."
  }

  validation {
    condition     = length(var.labels) <= 64
    error_message = "Maximum of 64 custom labels allowed."
  }
}

variable "excluded_project_patterns" {
  type        = list(string)
  description = "List of shell-style patterns to exclude specific projects from CSPM registration. Supports wildcards (* and ?). Projects matching these patterns will be excluded from asset inventory and log ingestion. Examples: 'sys-*', 'dev-?'."
  default     = []

  validation {
    condition = alltrue([
      for pattern in var.excluded_project_patterns : length(pattern) > 0
    ])
    error_message = "All excluded project patterns must be non-empty strings."
  }
}

# =============================================================================
# LOG INGESTION SETTINGS
# =============================================================================

variable "log_ingestion_settings" {
  description = "Configuration settings for log ingestion. Controls Pub/Sub topic and subscription settings, audit log types, schema validation, and allows using existing resources."
  type = object({
    message_retention_duration       = optional(string, "604800s")
    ack_deadline_seconds             = optional(number, 600)
    topic_message_retention_duration = optional(string, "604800s")
    audit_log_types                  = optional(list(string), ["activity", "system_event", "policy"])
    topic_storage_regions            = optional(list(string), [])
    enable_schema_validation         = optional(bool, false)
    schema_type                      = optional(string, "AVRO")
    schema_definition                = optional(string)
    existing_topic_name              = optional(string)
    existing_subscription_name       = optional(string)
    exclusion_filters                = optional(list(string), [])
  })
  default = {}
}

# =============================================================================
# AGENTLESS SCANNING SETTINGS
# =============================================================================

variable "enable_dspm" {
  type        = bool
  description = "Enable DSPM agentless scanning infrastructure"
  default     = false
}

variable "enable_vulnerability_scanning" {
  type        = bool
  description = "Enable agentless vulnerability scanning for GCP Compute Engine VMs"
  default     = false
}
variable "dspm_gcs_access" {
  type        = bool
  description = "Apply permissions for DSPM GCS bucket scanning"
  default     = true
}

variable "dspm_bigquery_access" {
  type        = bool
  description = "Apply permissions for DSPM BigQuery dataset scanning"
  default     = true
}

variable "dspm_cloudsql_access" {
  type        = bool
  description = "Apply permissions for DSPM Cloud SQL instance scanning"
  default     = true
}

variable "dspm_disk_access" {
  type        = bool
  description = "Apply permissions for DSPM VM scanning"
  default     = true
}

variable "agentless_scanning_role_arn" {
  type        = string
  description = "AWS Role ARN used by CrowdStrike agentless scanning for authentication via WIF. Required when enable_dspm is true and identity_source is aws-sts."
  default     = null

  validation {
    condition     = var.agentless_scanning_role_arn == null || can(regex("^arn:(aws|aws-us-gov|aws-cn):(iam|sts)::[0-9]{12}:(role|assumed-role)/.+", var.agentless_scanning_role_arn))
    error_message = "Agentless scanning Role ARN must be a valid AWS IAM role ARN or STS assumed role ARN format."
  }
}

variable "agentless_scanning_service_account_unique_id" {
  type        = string
  description = "Numeric unique ID of CrowdStrike's agentless scanning service account. Required when enable_dspm is true and identity_source is gcp-oidc."
  default     = null

  validation {
    condition     = var.agentless_scanning_service_account_unique_id == null || can(regex("^[0-9]+$", var.agentless_scanning_service_account_unique_id))
    error_message = "Agentless scanning service account unique ID must be a numeric string."
  }
}

variable "agentless_scanning_settings" {
  description = "Configuration settings for agentless scanning infrastructure. Controls scanning scope, VPC, and network settings."
  type = object({
    host_project_id  = optional(string)
    org_id           = optional(string)
    regions          = optional(set(string), [])
    deploy_cloud_nat = optional(bool, true)
    custom_vpc_configuration = optional(object({
      vpc_name = string
      subnets  = map(string)
    }))
  })
  default = {}
}

variable "falcon_cloud" {
  type        = string
  description = "CrowdStrike cloud environment. Set to 'us-gov-1' or 'us-gov-2' for government cloud deployments. Defaults to commercial cloud when null."
  default     = null

  validation {
    condition = var.falcon_cloud == null ? true : contains([
      "us-gov-1", "us-gov-2"
    ], var.falcon_cloud)
    error_message = "Falcon cloud must be null (for commercial) or one of: us-gov-1, us-gov-2."
  }
}

variable "falcon_host_override" {
  type        = string
  description = "Host name of the CrowdStrike API, with no scheme or path. Set it only when falcon_cloud cannot select your cloud. When it is set, the provider ignores falcon_cloud."
  default     = null

  validation {
    condition     = var.falcon_host_override == null ? true : can(regex("^[a-z0-9.-]+$", var.falcon_host_override))
    error_message = "falcon_host_override must be a host name such as api.example.com, with no scheme or path."
  }
}
