locals {
  containers = {
    pocket-id = {
      tags      = ["dev", "infra"]
      cores     = 1
      memory    = 1024
      disk_size = 20
    }

    traefik = {
      tags      = ["dev", "infra"]
      cores     = 1
      memory    = 1024
      disk_size = 20

      # Needed by Tailscale
      device_passthrough = ["/dev/net/tun"]
    }

    grafana = {
      tags      = ["dev", "infra"]
      cores     = 1
      memory    = 1024
      disk_size = 20
    }

    influxdb = {
      tags      = ["dev", "infra"]
      cores     = 2
      memory    = 2048
      disk_size = 20
    }

    mealie = {
      tags      = ["dev", "app"]
      cores     = 1
      memory    = 4096
      disk_size = 40
    }

    opencloud = {
      tags      = ["dev", "app"]
      cores     = 2
      memory    = 4096
      disk_size = 20

      mountpoint = [
        {
          mp_volume = "pve1"
          mp_size   = "128G"
          mp_path   = "/mnt/opencloud"
          mp_backup = true
        }
      ]
    }

    paperless = {
      tags      = ["dev", "app"]
      cores     = 2
      memory    = 4096
      disk_size = 20

      mountpoint = [
        {
          mp_volume = "pve1"
          mp_size   = "64G"
          mp_path   = "/mnt/paperless"
          mp_backup = true
        }
      ]
    }

    actual = {
      tags      = ["dev", "app"]
      cores     = 1
      memory    = 512
      disk_size = 40
    }
  }
}

module "container" {
  source   = "../../catalog/modules/container"
  for_each = local.containers

  node_name = "pve01"
  hostname  = each.key
  tags      = each.value.tags

  cores  = each.value.cores
  memory = each.value.memory

  disk_storage = "vms"
  disk_size    = each.value.disk_size

  mountpoint         = try(each.value.mountpoint, [])
  device_passthrough = try(each.value.device_passthrough, [])

  network_interface = "veth0"

  os_template_id = "local:vztmpl/debian-13-standard_13.1-2_amd64.tar.zst"
  os_type        = "debian"

  user_ssh_key_public = var.ssh_pub_key
  user_password       = var.virtual_environment_user_account_password
}
