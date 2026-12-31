variable "name" { type = string }
variable "node_name" { type = string }
variable "template_id" { type = number }
variable "datastore" { type = string }
variable "bridge" { type = string }
variable "gateway" { type = string }
variable "dns_domain" { type = string }
variable "username" { type = string }
variable "ssh_public_key" { type = string }
variable "vm" {
  type = object({
    id     = number
    cores  = number
    memory = number
    disk   = number
    ip     = string
    role   = string
  })
}
variable "dns_servers" {
  description = "DNS servers used by the virtual machines"
  type        = list(string)

  default = [
    "8.8.8.8",
    "1.1.1.1"
  ]
}
