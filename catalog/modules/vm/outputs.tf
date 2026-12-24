output "ipv4_address" {
  description = "First IPv4 address of the VM's network card, or null if the guest agent hasn't reported one."
  value = try(
    proxmox_virtual_environment_vm.vm.ipv4_addresses[
      index(
        proxmox_virtual_environment_vm.vm.mac_addresses,
        proxmox_virtual_environment_vm.vm.network_device[0].mac_address,
      )
    ][0],
    null,
  )
}
