output "actual_client_id" {
  value = pocketid_client.this["actual_budget"].id
}

output "actual_client_secret" {
  value     = pocketid_client.this["actual_budget"].client_secret
  sensitive = true
}

output "immich_client_id" {
  value = pocketid_client.this["immich"].id
}

output "immich_client_secret" {
  value     = pocketid_client.this["immich"].client_secret
  sensitive = true
}

output "mealie_client_id" {
  value = pocketid_client.this["mealie"].id
}

output "mealie_client_secret" {
  value     = pocketid_client.this["mealie"].client_secret
  sensitive = true
}

output "opencloud_client_id" {
  value = pocketid_client.this["opencloud"].client_id
}

output "opencloud_android_client_id" {
  value = pocketid_client.this["opencloud_android"].client_id
}

output "opencloud_ios_client_id" {
  value = pocketid_client.this["opencloud_ios"].client_id
}

output "paperless_ngx_client_id" {
  value = pocketid_client.this["paperless_ngx"].id
}

output "paperless_ngx_client_secret" {
  value     = pocketid_client.this["paperless_ngx"].client_secret
  sensitive = true
}
