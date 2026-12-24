output "pocket_id_ipv4_address" {
  value = module.container["pocket-id"].container_ipv4_address.veth0
}

output "traefik_ipv4_address" {
  value = module.container["traefik"].container_ipv4_address.veth0
}

output "grafana_ipv4_address" {
  value = module.container["grafana"].container_ipv4_address.veth0
}

output "influxdb_ipv4_address" {
  value = module.container["influxdb"].container_ipv4_address.veth0
}

output "actual_ipv4_address" {
  value = module.container["actual"].container_ipv4_address.veth0
}

output "mealie_ipv4_address" {
  value = module.container["mealie"].container_ipv4_address.veth0
}

output "opencloud_ipv4_address" {
  value = module.container["opencloud"].container_ipv4_address.veth0
}

output "paperless_ngx_ipv4_address" {
  value = module.container["paperless"].container_ipv4_address.veth0
}
