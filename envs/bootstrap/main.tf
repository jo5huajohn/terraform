module "vault" {
  source = "../../catalog/modules/vm"

  name      = "vault"
  node_name = "pve01"
  tags      = ["infra", "bootstrap", "terraform"]

  cores    = 2
  cpu_type = "host"
  memory   = 8192

  image_id       = proxmox_download_file.ubuntu_resolute_cloud_image.id
  disk_storage   = "vms"
  disk_interface = "scsi0"
  disk_size      = 128
  ssd            = true

  network_bridge = "vmbr0"

  # Match how this VM was created.
  os_type           = null
  pre_enrolled_keys = false

  # Built from the file names because the module needs the IDs at plan time,
  # and .id isn't known until the files exist.
  user_data_file_id = "local:snippets/${proxmox_virtual_environment_file.user_data_cloud_config.source_raw[0].file_name}"
  meta_data_file_id = "local:snippets/${proxmox_virtual_environment_file.vault_meta_data.source_raw[0].file_name}"
}
