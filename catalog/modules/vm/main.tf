terraform {
  required_providers {
    proxmox = {
      source  = "bpg/proxmox"
      version = ">= 0.127.0"
    }
  }
}

# Every VM gets the aniseed user, which Ansible and manual maintenance rely on.
# Uploading snippets needs SSH access to the node in the provider config.
resource "proxmox_virtual_environment_file" "user_data" {
  count = var.user_data_file_id == null ? 1 : 0

  content_type = "snippets"
  datastore_id = "local"
  node_name    = var.node_name

  source_raw {
    data      = file("${path.module}/cloud-config.yml")
    file_name = "${var.name}-cloud-config.yml"
  }

  # Cloud-init only runs on first boot, and the VM needs this exact file to
  # start. Later edits or a rename must not replace it.
  lifecycle {
    ignore_changes = [source_raw]
  }
}

resource "proxmox_virtual_environment_file" "meta_data" {
  count = var.meta_data_file_id == null ? 1 : 0

  content_type = "snippets"
  datastore_id = "local"
  node_name    = var.node_name

  source_raw {
    data      = "local-hostname: ${var.name}\n"
    file_name = "${var.name}-meta-data.yml"
  }

  lifecycle {
    ignore_changes = [source_raw]
  }
}

resource "proxmox_virtual_environment_vm" "vm" {
  name      = var.name
  node_name = var.node_name
  tags      = var.tags

  on_boot         = var.on_boot
  stop_on_destroy = var.stop_on_destroy

  bios          = "ovmf"
  machine       = "q35"
  scsi_hardware = "virtio-scsi-single"

  agent {
    enabled = true
  }

  cpu {
    cores = var.cores
    type  = var.cpu_type
  }

  disk {
    datastore_id = var.disk_storage
    import_from  = var.image_id
    interface    = var.disk_interface
    iothread     = var.iothread
    discard      = var.discard
    size         = var.disk_size
    ssd          = var.ssd
  }

  dynamic "disk" {
    for_each = var.data_disks
    content {
      interface    = disk.key
      datastore_id = disk.value.datastore_id
      size         = disk.value.size
      iothread     = disk.value.iothread
      discard      = disk.value.discard
      ssd          = disk.value.ssd
    }
  }

  efi_disk {
    datastore_id      = var.disk_storage
    type              = "4m"
    pre_enrolled_keys = var.pre_enrolled_keys
  }

  initialization {
    datastore_id = var.disk_storage

    ip_config {
      ipv4 {
        address = "dhcp"
      }
      ipv6 {
        address = "auto"
      }
    }

    user_data_file_id = var.user_data_file_id == null ? proxmox_virtual_environment_file.user_data[0].id : var.user_data_file_id
    meta_data_file_id = var.meta_data_file_id == null ? proxmox_virtual_environment_file.meta_data[0].id : var.meta_data_file_id
  }

  memory {
    dedicated = var.memory
  }

  dynamic "hostpci" {
    for_each = var.pci_devices
    content {
      device = hostpci.key
      id     = hostpci.value.id
      pcie   = hostpci.value.pcie
      rombar = hostpci.value.rombar
      xvga   = hostpci.value.xvga
    }
  }

  network_device {
    bridge = var.network_bridge
  }

  dynamic "serial_device" {
    for_each = var.serial_console ? [1] : []
    content {
      device = "socket"
    }
  }

  dynamic "operating_system" {
    for_each = var.os_type == null ? [] : [var.os_type]
    content {
      type = operating_system.value
    }
  }

  lifecycle {
    prevent_destroy = true

    # Cloud-init only runs on first boot; changing these files later would
    # otherwise replace the VM.
    ignore_changes = [
      initialization[0].user_data_file_id,
      initialization[0].meta_data_file_id,
    ]
  }
}
