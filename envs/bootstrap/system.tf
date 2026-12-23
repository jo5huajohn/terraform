resource "proxmox_acme_dns_plugin" "acme_cf" {
  plugin = "cloudflare-dns-lab42"
  api    = "cf"

  # Write-only: never stored in state. Bump the version when a value changes.
  data_wo_version = 1
  data_wo = {
    CF_Account_ID = var.acme_dns_cf_account_id
    CF_Email      = var.acme_dns_cf_email
    CF_Token      = var.acme_dns_cf_token
    CF_Zone_ID    = var.acme_dns_cf_zone_id
  }
}

resource "proxmox_virtual_environment_time" "timezone" {
  for_each = toset(["pve01", "valkyrie"])

  node_name = each.key
  time_zone = var.time_zone
}

module "journald_pve01" {
  source    = "./modules/journald"
  providers = { system = system.pve01 }
}

module "journald_valkyrie" {
  source    = "./modules/journald"
  providers = { system = system.valkyrie }
}

module "zpool_scrub_pve01" {
  source    = "./modules/zpool-scrub"
  providers = { system = system.pve01 }

  pool = "pve1"
}
