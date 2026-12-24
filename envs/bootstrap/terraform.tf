terraform {
  required_version = ">= 1.11" # write-only arguments

  required_providers {
    proxmox = {
      source  = "bpg/proxmox"
      version = ">= 0.127.0"
    }
    system = {
      source  = "neuspaces/system"
      version = ">= 0.5.0"
    }
  }
}
