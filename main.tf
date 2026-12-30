module "vm" {
  source         = "./modules/vm"
  for_each       = var.vms
  name           = each.key
  vm             = each.value
  node_name      = var.node_name
  template_id    = var.template_id
  datastore      = var.datastore
  bridge         = var.bridge
  gateway        = var.gateway
  username       = var.username
  ssh_public_key = var.ssh_public_key
}
