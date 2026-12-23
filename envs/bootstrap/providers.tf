provider "proxmox" {
  endpoint  = "https://${var.virtual_environment_address}:8006"
  api_token = var.virtual_environment_api_token

  ssh {
    agent    = true
    username = "root"
  }
}

provider "system" {
  alias = "pve01"

  ssh {
    host = "${var.virtual_environment_address}"
    agent = true
    user = "root"
  }
}

provider "system" {
  alias = "valkyrie"

  ssh {
    host  = var.valkyrie_address
    agent = true
    user  = "root"
  }
}
