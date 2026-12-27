locals {
  apps = {
    calibre = {
      node_name = "pve01"
      tags      = ["app", "prod"]
      memory    = 4096

      mountpoint = [
        {
          mp_volume = "pve1"
          mp_size   = "64G"
          mp_path   = "/mnt/calibre"
          mp_backup = true
        }
      ]

    }

    caldav = {
      node_name = "valkyrie"
      tags      = ["app", "prod"]
    }
  }
}

resource "proxmox_virtual_environment_vm" "haos_vm" {
  name      = "homeassistant"
  node_name = "pve01"
  tags      = ["app", "prod", "terraform"]

  stop_on_destroy = true

  bios          = "ovmf"
  machine       = "q35"
  scsi_hardware = "virtio-scsi-single"

  agent {
    enabled = true
  }

  cpu {
    cores = 2
    type  = "host"
  }

  disk {
    datastore_id = "vms"
    import_from  = "local:import/haos_ova-18.1.qcow2"
    interface    = "scsi0"
    iothread     = true
    discard      = "on"
    size         = 128
    ssd          = true
  }

  efi_disk {
    datastore_id      = "vms"
    type              = "4m"
    pre_enrolled_keys = false
  }

  initialization {
    datastore_id = "vms"

    ip_config {
      ipv4 {
        address = "dhcp"
      }
      ipv6 {
        address = "auto"
      }
    }

    user_account {
      keys     = [trimspace(var.ssh_pub_key)]
      username = var.virtual_environment_vm_username
    }
  }

  memory {
    dedicated = 2048
    floating  = 2048
  }

  network_device {
    bridge = "vmbr0"
  }

  operating_system {
    type = "other"
  }

  serial_device {
    device = "socket"
  }

  # Matched by vendor:product ID, so they work in any USB port.
  usb {
    host = "1915:0000"
    usb3 = true
  }

  usb {
    host = "10c4:ea60"
    usb3 = false
  }

  lifecycle {
    prevent_destroy = true
    ignore_changes  = [initialization[0].user_account]
  }
}

resource "proxmox_virtual_environment_vm" "immich_vm" {
  name      = "immich"
  node_name = "pve01"
  tags      = ["app", "prod"]

  clone {
    vm_id = proxmox_virtual_environment_vm.ubuntu_noble_cloud_image_template.id
  }

  cpu {
    cores = 3
    type  = "host"
  }

  disk {
    datastore_id = "pve1"
    interface    = "scsi1"
    iothread     = true
    discard      = "on"
    size         = 256
  }

  initialization {
    datastore_id = "vms"

    ip_config {
      ipv4 {
        address = "dhcp"
      }
      ipv6 {
        address = "auto"
      }
    }

    user_data_file_id = proxmox_virtual_environment_file.cloud_config.id
  }

  memory {
    dedicated = 8192
  }

  network_device {
    bridge = "vmbr0"
  }

  lifecycle {
    prevent_destroy = true

    # Only used at creation; a new template or cloud-config must not rebuild it.
    ignore_changes = [
      clone,
      initialization[0].user_data_file_id,
    ]
  }
}

module "container_app" {
  source   = "../../catalog/modules/container"
  for_each = local.apps

  node_name           = each.value.node_name
  hostname            = each.key
  tags                = each.value.tags
  memory              = try(each.value.memory, null)
  mountpoint          = try(each.value.mountpoint, [])
  user_ssh_key_public = var.ssh_pub_key
  user_password       = var.virtual_environment_user_account_password
}
