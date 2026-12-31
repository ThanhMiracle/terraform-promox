variable "proxmox_endpoint" { type = string }
variable "proxmox_insecure" {
  type    = bool
  default = false
}
variable "node_name" { type = string }
variable "template_id" { type = number }
variable "datastore" {
  type    = string
  default = "local-lvm"
}
variable "bridge" {
  type    = string
  default = "vmbr0"
}
variable "gateway" { type = string }
variable "dns_domain" {
  type    = string
  default = null
}
variable "ssh_public_key" { type = string }
variable "username" {
  type    = string
  default = "ubuntu"
}
variable "api_vip" { type = string }
variable "vms" {
  type = map(object({
    id     = number
    cores  = number
    memory = number
    disk   = number
    ip     = string
    role   = string
  }))
  validation {
    condition     = length(distinct([for vm in values(var.vms) : vm.id])) == length(var.vms) && length(distinct([for vm in values(var.vms) : vm.ip])) == length(var.vms)
    error_message = "VM IDs and IP addresses must be unique."
  }
}
