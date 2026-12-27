variable "environment" {
  description = "Environment name, used in resource names and tags."
  type        = string
  default     = "dev"

  validation {
    condition     = contains(["dev", "test", "prod"], var.environment)
    error_message = "environment must be dev, test or prod."
  }
}

variable "location" {
  description = "Azure region for all resources."
  type        = string
  default     = "swedencentral"
}

variable "hub_address_space" {
  description = "CIDR range of the hub network."
  type        = string
  default     = "10.0.0.0/16"

  validation {
    condition     = can(cidrhost(var.hub_address_space, 0))
    error_message = "hub_address_space must be a valid CIDR range, for example 10.0.0.0/16."
  }
}

variable "spokes" {
  description = "Spoke networks, keyed by name. Ranges must not overlap with the hub or each other."
  type = map(object({
    address_space = string
    subnets       = map(string)
  }))

  default = {
    workload = {
      address_space = "10.1.0.0/16"
      subnets = {
        app  = "10.1.1.0/24"
        data = "10.1.2.0/24"
      }
    }
    shared = {
      address_space = "10.2.0.0/16"
      subnets = {
        tools = "10.2.1.0/24"
      }
    }
  }

  validation {
    condition     = alltrue([for s in values(var.spokes) : can(cidrhost(s.address_space, 0))])
    error_message = "Every spoke address_space must be a valid CIDR range."
  }
}
