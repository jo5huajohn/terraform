resource "proxmox_virtual_environment_file" "cloud_config" {
  content_type = "snippets"
  datastore_id = "local"
  node_name    = "pve01"
  overwrite    = true

  source_file {
    path = "./cloud-config.yml"
  }

  # A new modification time (e.g. a fresh clone) would replace this file and
  # every VM that uses it. Cloud-init only runs on first boot anyway.
  lifecycle {
    ignore_changes = [source_file[0].changed]
  }
}
