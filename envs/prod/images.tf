resource "proxmox_download_file" "ubuntu_noble_cloud_image" {
  content_type = "import"
  datastore_id = "local"
  node_name    = "pve01"
  url          = "https://cloud-images.ubuntu.com/noble/current/noble-server-cloudimg-amd64.img"
  file_name    = "noble-server-cloudimg-amd64.qcow2"

  # The URL always points at the latest build. Don't replace the image when
  # Ubuntu publishes a new one; refresh it with -replace instead.
  overwrite = false
}
