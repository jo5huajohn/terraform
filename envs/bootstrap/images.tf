resource "proxmox_download_file" "ubuntu_resolute_cloud_image" {
  content_type = "import"
  datastore_id = "local"
  node_name    = "pve01"
  url          = "https://cloud-images.ubuntu.com/resolute/current/resolute-server-cloudimg-amd64.img"
  file_name    = "resolute-server-cloudimg-amd64.qcow2"
}

resource "proxmox_download_file" "debian_13_container_template" {
  for_each = toset(["pve01", "valkyrie"])

  content_type        = "vztmpl"
  datastore_id        = "local"
  node_name           = each.key
  url                 = "https://download.proxmox.com/images/system/debian-13-standard_13.6-1_amd64.tar.zst"
  file_name           = "debian-13-standard_13.6-1_amd64.tar.zst"
  overwrite_unmanaged = true
}
