variable "container_connected_registries" {
  description = <<EOT
Map of container_connected_registries, attributes below
Required:
    - container_registry_id
    - name
    - sync_token_id
Optional:
    - audit_log_enabled
    - client_token_ids
    - log_level
    - mode
    - parent_registry_id
    - sync_message_ttl
    - sync_schedule
    - sync_window
    - notification (block):
        - action (required)
        - digest (optional)
        - name (required)
        - tag (optional)
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    container_registry_id = string
    name                  = string
    sync_token_id         = string
    audit_log_enabled     = optional(bool)
    client_token_ids      = optional(list(string))
    log_level             = optional(string)
    mode                  = optional(string)
    parent_registry_id    = optional(string)
    sync_message_ttl      = optional(string)
    sync_schedule         = optional(string)
    sync_window           = optional(string)
    notification = optional(list(object({
      action = string
      digest = optional(string)
      name   = string
      tag    = optional(string)
    })))
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.container_connected_registries : (
        (can(regex("^[a-zA-Z0-9]+$", v.name))) && (length(v.name) >= 5 && length(v.name) <= 50)
      )
    ])
    error_message = "all of: alpha numeric characters only are allowed; must be between 5 and 50 characters"
  }
  validation {
    condition = alltrue([
      for k, v in var.container_connected_registries : (
        can(regex("^(/[^/]+/[^/]+)+$", v.container_registry_id))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.container_connected_registries : (
        v.parent_registry_id == null || ((can(regex("^(/[^/]+/[^/]+)+$", v.parent_registry_id))) || (can(regex("^(/[^/]+/[^/]+)+$", v.parent_registry_id))))
      )
    ])
    error_message = "any of: must be a valid Azure resource ID; must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.container_connected_registries : (
        can(regex("^(/[^/]+/[^/]+)+$", v.sync_token_id))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.container_connected_registries : (
        v.sync_schedule == null || (length(v.sync_schedule) > 0)
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.container_connected_registries : (
        v.mode == null || (contains(["Mirror", "ReadOnly", "ReadWrite", "Registry"], v.mode))
      )
    ])
    error_message = "must be one of: \"Mirror\", \"ReadOnly\", \"ReadWrite\", \"Registry\""
  }
  validation {
    condition = alltrue([
      for k, v in var.container_connected_registries : (
        v.notification == null || alltrue([for item in v.notification : (length(item.name) > 0)])
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.container_connected_registries : (
        v.notification == null || alltrue([for item in v.notification : (item.tag == null || (length(item.tag) > 0))])
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.container_connected_registries : (
        v.notification == null || alltrue([for item in v.notification : (item.digest == null || (length(item.digest) > 0))])
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.container_connected_registries : (
        v.notification == null || alltrue([for item in v.notification : (contains(["push", "delete", "*"], item.action))])
      )
    ])
    error_message = "must be one of: \"push\", \"delete\", \"*\""
  }
  validation {
    condition = alltrue([
      for k, v in var.container_connected_registries : (
        v.client_token_ids == null || (alltrue([for x in v.client_token_ids : can(regex("^(/[^/]+/[^/]+)+$", x))]))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.container_connected_registries : (
        v.log_level == null || (contains(["Debug", "Error", "Information", "None", "Warning"], v.log_level))
      )
    ])
    error_message = "must be one of: \"Debug\", \"Error\", \"Information\", \"None\", \"Warning\""
  }
  # Note: 2 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

