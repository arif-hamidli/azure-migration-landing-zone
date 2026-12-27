variable "name" {
  description = "Base name, used as vnet-<name> and nsg-<name>-<subnet>."
  type        = string
}

variable "location" {
  description = "Azure region."
  type        = string
}

variable "resource_group_name" {
  description = "Resource group to create the network in."
  type        = string
}

variable "address_space" {
  description = "CIDR range of the network."
  type        = string
}

variable "subnets" {
  description = "Subnet CIDR ranges, keyed by subnet name."
  type        = map(string)
}

variable "inbound_rules" {
  description = "Inbound security rules applied to every subnet."
  type = list(object({
    name     = string
    priority = number
    access   = string
    protocol = string
    port     = string
    source   = string
  }))
  default = []

  validation {
    condition     = length(distinct([for r in var.inbound_rules : r.priority])) == length(var.inbound_rules)
    error_message = "Each inbound rule needs its own priority."
  }
}

variable "tags" {
  description = "Tags for all resources."
  type        = map(string)
  default     = {}
}
