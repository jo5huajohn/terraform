terraform {
  required_providers {
    proxmox = {
      source  = "bpg/proxmox"
      version = ">= 0.127.0"
    }
  }
}

data "proxmox_file" "os_template" {
  content_type = "vztmpl"
  datastore_id = "local"
  file_name    = var.os_template_file_name
  node_name    = var.node_name
}

resource "proxmox_virtual_environment_container" "container" {
  lifecycle {
    prevent_destroy = true
    ignore_changes = [
      initialization[0].user_account,
      operating_system[0].template_file_id,
    ]
  }

  node_name    = var.node_name
  unprivileged = true

  # Move the container instead of recreating it when node_name changes.
  migrate = true

  tags = var.tags

  cpu {
    cores = var.cores
  }

  disk {
    datastore_id = var.disk_storage
    size         = var.disk_size
  }

  initialization {
    hostname = var.hostname

    ip_config {
      ipv4 {
        address = "dhcp"
      }
      ipv6 {
        address = "auto"
      }
    }

    user_account {
      keys = [
        trimspace(var.user_ssh_key_public)
      ]
      password = var.user_password
    }
  }

  memory {
    dedicated = var.memory
  }

  dynamic "mount_point" {
    for_each = (var.mountpoint != null ? var.mountpoint : [])
    content {
      volume    = mount_point.value.mp_volume
      size      = mount_point.value.mp_size
      path      = mount_point.value.mp_path
      backup    = mount_point.value.mp_backup
      read_only = mount_point.value.mp_read_only
    }
  }

  dynamic "device_passthrough" {
    for_each = var.device_passthrough
    content {
      path = device_passthrough.value
      mode = "0660"
    }
  }

  network_interface {
    name = var.network_interface
  }

  # The outputs need this interface's IPv4, not a Docker bridge or IPv6 address.
  wait_for_ip {
    ipv4       = true
    interfaces = [var.network_interface]
  }

  operating_system {
    template_file_id = data.proxmox_file.os_template.id
    type             = var.os_type
  }

  features {
    nesting = true
  }
}
