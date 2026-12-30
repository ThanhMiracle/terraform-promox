output "vm_ids" {
  value = {
    for name, vm in module.vm : name => vm.id
  }
}

output "resources" {
  value = {
    vcpu     = sum([for vm in values(var.vms) : vm.cores])
    ram_mib  = sum([for vm in values(var.vms) : vm.memory])
    disk_gib = sum([for vm in values(var.vms) : vm.disk])
  }
}

output "ansible_inventory" {
  value = join("\n", concat(
    [
      "[all:vars]",
      "ansible_user=${var.username}",
      "kube_api_vip=${var.api_vip}"
    ],

    flatten([
      for role in distinct([
        for vm in values(var.vms) : vm.role
        ]) : concat(
        ["", "[${role}]"],
        [
          for name, vm in var.vms :
          "${name} ansible_host=${split("/", vm.ip)[0]}"
          if vm.role == role
        ]
      )
    ]),

    ["", "[etcd]"],

    [
      for name, vm in var.vms : name
      if contains(["control_plane", "storage"], vm.role)
    ]
  ))
}