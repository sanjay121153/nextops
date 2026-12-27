# Inputs of the network child module. The root module passes every value; nothing is hard-coded here.

variable "name_prefix" {
  type = string
}

variable "resource_group_name" {
  type = string
}

variable "location" {
  type = string
}

variable "address_space" {
  type = list(string)
}

variable "subnets" {
  type = map(object({
    address_prefixes = list(string)
  }))
}

variable "nsg_rules" {
  type = map(object({
    priority               = number
    direction              = string
    access                 = string
    protocol               = string
    destination_port_range = string
    source_address_prefix  = string
  }))
  default = {}
}

variable "tags" {
  type    = map(string)
  default = {}
}
