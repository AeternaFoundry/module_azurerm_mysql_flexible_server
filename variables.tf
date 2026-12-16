variable "mysql_flexible_servers" {
  description = <<EOT
Map of mysql_flexible_servers, attributes below
Required:
    - location
    - name
    - resource_group_name
Optional:
    - administrator_login
    - administrator_password
    - administrator_password_key_vault_id (with administrator_password_key_vault_secret_name, reads administrator_password from Key Vault instead)
    - administrator_password_key_vault_secret_name (with administrator_password_key_vault_id, reads administrator_password from Key Vault instead)
    - administrator_password_wo
    - administrator_password_wo_version
    - backup_retention_days
    - create_mode
    - delegated_subnet_id
    - geo_redundant_backup_enabled
    - point_in_time_restore_time_in_utc
    - private_dns_zone_id
    - public_network_access
    - replication_role
    - sku_name
    - source_server_id
    - tags
    - version
    - zone
    - customer_managed_key (block):
        - geo_backup_key_vault_key_id (optional)
        - geo_backup_user_assigned_identity_id (optional)
        - key_vault_key_id (optional)
        - primary_user_assigned_identity_id (optional)
    - high_availability (block):
        - mode (required)
        - standby_availability_zone (optional)
    - identity (block):
        - identity_ids (required)
        - type (required)
    - maintenance_window (block):
        - day_of_week (optional)
        - start_hour (optional)
        - start_minute (optional)
    - storage (block):
        - auto_grow_enabled (optional)
        - io_scaling_enabled (optional)
        - iops (optional)
        - log_on_disk_enabled (optional)
        - size_gb (optional)
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    location                                     = string
    name                                         = string
    resource_group_name                          = string
    administrator_login                          = optional(string)
    administrator_password                       = optional(string)
    administrator_password_key_vault_id          = optional(string)
    administrator_password_key_vault_secret_name = optional(string)
    administrator_password_wo                    = optional(string)
    administrator_password_wo_version            = optional(number)
    backup_retention_days                        = optional(number)
    create_mode                                  = optional(string)
    delegated_subnet_id                          = optional(string)
    geo_redundant_backup_enabled                 = optional(bool)
    point_in_time_restore_time_in_utc            = optional(string)
    private_dns_zone_id                          = optional(string)
    public_network_access                        = optional(string)
    replication_role                             = optional(string)
    sku_name                                     = optional(string)
    source_server_id                             = optional(string)
    tags                                         = optional(map(string))
    version                                      = optional(string)
    zone                                         = optional(string)
    customer_managed_key = optional(object({
      geo_backup_key_vault_key_id          = optional(string)
      geo_backup_user_assigned_identity_id = optional(string)
      key_vault_key_id                     = optional(string)
      primary_user_assigned_identity_id    = optional(string)
    }))
    high_availability = optional(object({
      mode                      = string
      standby_availability_zone = optional(string)
    }))
    identity = optional(object({
      identity_ids = set(string)
      type         = string
    }))
    maintenance_window = optional(object({
      day_of_week  = optional(number)
      start_hour   = optional(number)
      start_minute = optional(number)
    }))
    storage = optional(object({
      auto_grow_enabled   = optional(bool)
      io_scaling_enabled  = optional(bool)
      iops                = optional(number)
      log_on_disk_enabled = optional(bool)
      size_gb             = optional(number)
    }))
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.mysql_flexible_servers : (
        (v.administrator_password_key_vault_id == null) == (v.administrator_password_key_vault_secret_name == null)
      )
    ])
    error_message = "must set both administrator_password_key_vault_id and administrator_password_key_vault_secret_name, or neither"
  }
  validation {
    condition = alltrue([
      for k, v in var.mysql_flexible_servers : (
        (length(v.name) >= 3 && length(v.name) <= 63) && (can(regex("^[a-z0-9]([a-z0-9-]+[a-z0-9])?$", v.name)))
      )
    ])
    error_message = "all of: must be between 3 and 63 characters; must only contains numbers, lowercase characters and '-'"
  }
  validation {
    condition = alltrue([
      for k, v in var.mysql_flexible_servers : (
        length(v.resource_group_name) <= 90
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) > 90]"
  }
  validation {
    condition = alltrue([
      for k, v in var.mysql_flexible_servers : (
        !endswith(v.resource_group_name, ".")
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must not end with \".\"]"
  }
  validation {
    condition = alltrue([
      for k, v in var.mysql_flexible_servers : (
        length(v.resource_group_name) != 0
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) == 0]"
  }
  validation {
    condition = alltrue([
      for k, v in var.mysql_flexible_servers : (
        can(regex("^[-\\w._()]+$", v.resource_group_name))
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must match ^[-\\w._()]+$]"
  }
  validation {
    condition = alltrue([
      for k, v in var.mysql_flexible_servers : (
        length(trimspace(v.location)) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.mysql_flexible_servers : (
        v.administrator_login == null || ((length(v.administrator_login) >= 1 && length(v.administrator_login) <= 32) && (can(regex("^[a-zA-Z0-9_]*$", v.administrator_login))))
      )
    ])
    error_message = "all of: must be between 1 and 32 characters; must only contain characters, numbers or '_' (1 further check(s) enforced by the provider, not mirrored here)"
  }
  validation {
    condition = alltrue([
      for k, v in var.mysql_flexible_servers : (
        v.administrator_password == null || (length(v.administrator_password) >= 8)
      )
    ])
    error_message = "[from validate.FlexibleServerAdministratorPassword: invalid when len(value) < 8]"
  }
  validation {
    condition = alltrue([
      for k, v in var.mysql_flexible_servers : (
        v.administrator_password == null || (length(v.administrator_password) <= 128)
      )
    ])
    error_message = "[from validate.FlexibleServerAdministratorPassword: invalid when len(value) > 128]"
  }
  validation {
    condition = alltrue([
      for k, v in var.mysql_flexible_servers : (
        v.administrator_password_wo == null || (length(v.administrator_password_wo) >= 8)
      )
    ])
    error_message = "[from validate.FlexibleServerAdministratorPassword: invalid when len(value) < 8]"
  }
  validation {
    condition = alltrue([
      for k, v in var.mysql_flexible_servers : (
        v.administrator_password_wo == null || (length(v.administrator_password_wo) <= 128)
      )
    ])
    error_message = "[from validate.FlexibleServerAdministratorPassword: invalid when len(value) > 128]"
  }
  validation {
    condition = alltrue([
      for k, v in var.mysql_flexible_servers : (
        v.backup_retention_days == null || (v.backup_retention_days >= 1 && v.backup_retention_days <= 35)
      )
    ])
    error_message = "must be between 1 and 35"
  }
  validation {
    condition = alltrue([
      for k, v in var.mysql_flexible_servers : (
        v.create_mode == null || (contains(["Default", "GeoRestore", "PointInTimeRestore", "Replica"], v.create_mode))
      )
    ])
    error_message = "must be one of: \"Default\", \"GeoRestore\", \"PointInTimeRestore\", \"Replica\""
  }
  validation {
    condition = alltrue([
      for k, v in var.mysql_flexible_servers : (
        v.customer_managed_key == null || (v.customer_managed_key.primary_user_assigned_identity_id == null || (can(regex("^(/[^/]+/[^/]+)+$", v.customer_managed_key.primary_user_assigned_identity_id))))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.mysql_flexible_servers : (
        v.customer_managed_key == null || (v.customer_managed_key.geo_backup_user_assigned_identity_id == null || (can(regex("^(/[^/]+/[^/]+)+$", v.customer_managed_key.geo_backup_user_assigned_identity_id))))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.mysql_flexible_servers : (
        v.delegated_subnet_id == null || (can(regex("^(/[^/]+/[^/]+)+$", v.delegated_subnet_id)))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.mysql_flexible_servers : (
        v.high_availability == null || (contains(["ZoneRedundant", "SameZone"], v.high_availability.mode))
      )
    ])
    error_message = "must be one of: \"ZoneRedundant\", \"SameZone\""
  }
  validation {
    condition = alltrue([
      for k, v in var.mysql_flexible_servers : (
        v.identity == null || (contains(["UserAssigned"], v.identity.type))
      )
    ])
    error_message = "must be one of: \"UserAssigned\""
  }
  validation {
    condition = alltrue([
      for k, v in var.mysql_flexible_servers : (
        v.identity == null || (alltrue([for x in v.identity.identity_ids : can(regex("^(/[^/]+/[^/]+)+$", x))]))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.mysql_flexible_servers : (
        v.maintenance_window == null || (v.maintenance_window.day_of_week == null || (v.maintenance_window.day_of_week >= 0 && v.maintenance_window.day_of_week <= 6))
      )
    ])
    error_message = "must be between 0 and 6"
  }
  validation {
    condition = alltrue([
      for k, v in var.mysql_flexible_servers : (
        v.maintenance_window == null || (v.maintenance_window.start_hour == null || (v.maintenance_window.start_hour >= 0 && v.maintenance_window.start_hour <= 23))
      )
    ])
    error_message = "must be between 0 and 23"
  }
  validation {
    condition = alltrue([
      for k, v in var.mysql_flexible_servers : (
        v.maintenance_window == null || (v.maintenance_window.start_minute == null || (v.maintenance_window.start_minute >= 0 && v.maintenance_window.start_minute <= 59))
      )
    ])
    error_message = "must be between 0 and 59"
  }
  validation {
    condition = alltrue([
      for k, v in var.mysql_flexible_servers : (
        v.private_dns_zone_id == null || (can(regex("^(/[^/]+/[^/]+)+$", v.private_dns_zone_id)))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.mysql_flexible_servers : (
        v.public_network_access == null || (contains(["Disabled", "Enabled"], v.public_network_access))
      )
    ])
    error_message = "must be one of: \"Disabled\", \"Enabled\""
  }
  validation {
    condition = alltrue([
      for k, v in var.mysql_flexible_servers : (
        v.replication_role == null || (contains(["None"], v.replication_role))
      )
    ])
    error_message = "must be one of: \"None\""
  }
  validation {
    condition = alltrue([
      for k, v in var.mysql_flexible_servers : (
        v.sku_name == null || (can(regex("^(B_(Standard_B(1|1m|2|2m|4m|8m|12m|16m|20m)s))|(GP_(Standard_D(2|4|8|16|32|48|64)ds_v4)|(Standard_D(2|4|8|16|32|48|64)ads_v5))|(MO_((Standard_E(2|4|8|16|20|32|48|64|80i)ds_v4)|(Standard_E(2|2a|4|4a|8|8a|16|16a|20|20a|32|32a|48|48a|64|64a|96|96a)ds_v5)))$", v.sku_name)))
      )
    ])
    error_message = "is not a valid sku name"
  }
  validation {
    condition = alltrue([
      for k, v in var.mysql_flexible_servers : (
        v.source_server_id == null || (can(regex("^(/[^/]+/[^/]+)+$", v.source_server_id)))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.mysql_flexible_servers : (
        v.storage == null || (v.storage.iops == null || (v.storage.iops >= 360 && v.storage.iops <= 48000))
      )
    ])
    error_message = "must be between 360 and 48000"
  }
  validation {
    condition = alltrue([
      for k, v in var.mysql_flexible_servers : (
        v.storage == null || (v.storage.size_gb == null || (v.storage.size_gb >= 20 && v.storage.size_gb <= 16384))
      )
    ])
    error_message = "must be between 20 and 16384"
  }
  validation {
    condition = alltrue([
      for k, v in var.mysql_flexible_servers : (
        v.version == null || (contains(["5.7", "8.0.21", "8.4"], v.version))
      )
    ])
    error_message = "must be one of: \"5.7\", \"8.0.21\", \"8.4\""
  }
  validation {
    condition = alltrue([
      for k, v in var.mysql_flexible_servers : (
        v.tags == null || (length(v.tags) <= 50)
      )
    ])
    error_message = "[from tags.Validate: invalid when len(value) > 50]"
  }
  # Note: 10 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

