locals {
  groups = {
    admin = {
      friendly_name = "Administrators"
      custom_claims = {
        opencloudRoles = "admin"
        immichRole     = "admin"
      }
    }

    users = {
      friendly_name = "Users"
      custom_claims = {
        opencloudRoles = "user"
        immichRole     = "user"
      }
    }

    opencloud_spaceadmins = {
      friendly_name = "Opencloud Space Admins"
      custom_claims = {
        opencloudRoles = "opencloudSpaceAdmin"
      }
    }

    opencloud_guests = {
      friendly_name = "Opencloud Guests"
      custom_claims = {
        opencloudRoles = "opencloudGuest"
      }
    }
  }

  default_groups   = ["admin", "users"]
  opencloud_groups = ["admin", "users", "opencloud_spaceadmins", "opencloud_guests"]

  clients = {
    actual_budget = {
      name       = "Actual Budget"
      launch_url = "https://budget.dev.lab42.me/login"
      callback_urls = [
        "https://budget.dev.lab42.me/openid/callback",
      ]
    }

    immich = {
      name       = "Immich"
      launch_url = "https://immich.dev.lab42.me/login"
      callback_urls = [
        "https://immich.dev.lab42.me/auth/login",
        "https://immich.dev.lab42.me/user-settings",
        "app.immich:///oauth-callback",
      ]
    }

    mealie = {
      name       = "Mealie"
      launch_url = "https://mealie.dev.lab42.me/login"
      callback_urls = [
        "https://mealie.dev.lab42.me",
        "https://mealie.dev.lab42.me/login",
        "https://mealie.dev.lab42.me/login?direct=1",
      ]
    }

    opencloud = {
      name       = "OpenCloud"
      client_id  = "web"
      is_public  = true
      groups     = local.opencloud_groups
      launch_url = "https://opencloud.dev.lab42.me"
      callback_urls = [
        "https://opencloud.dev.lab42.me/",
        "https://opencloud.dev.lab42.me/oidc-callback.html",
        "https://opencloud.dev.lab42.me/oidc-silent-redirect.html",
      ]
      logout_callback_urls = [
        "https://opencloud.dev.lab42.me/",
      ]
    }

    opencloud_android = {
      name       = "OpenCloud Android"
      client_id  = "OpenCloudAndroid"
      is_public  = true
      groups     = local.opencloud_groups
      launch_url = "https://opencloud.dev.lab42.me"
      callback_urls = [
        "oc://android.opencloud.eu",
      ]
    }

    opencloud_ios = {
      name       = "OpenCloud iOS"
      client_id  = "OpenCloudIOS"
      is_public  = true
      groups     = local.opencloud_groups
      launch_url = "https://opencloud.dev.lab42.me"
      callback_urls = [
        "oc://ios.opencloud.eu",
      ]
    }

    paperless_ngx = {
      name       = "Paperless-ngx"
      launch_url = "https://paperless.dev.lab42.me"
      callback_urls = [
        "https://paperless.dev.lab42.me/accounts/oidc/pocket-id/login/callback/",
      ]
    }
  }
}

resource "pocketid_group" "this" {
  for_each = local.groups

  name          = each.key
  friendly_name = each.value.friendly_name
  custom_claims = each.value.custom_claims
}

resource "pocketid_client" "this" {
  for_each = local.clients

  name      = each.value.name
  client_id = try(each.value.client_id, null)

  callback_urls        = each.value.callback_urls
  logout_callback_urls = try(each.value.logout_callback_urls, null)
  launch_url           = each.value.launch_url

  is_public    = try(each.value.is_public, false)
  pkce_enabled = true

  allowed_user_groups = [
    for group in try(each.value.groups, local.default_groups) : pocketid_group.this[group].id
  ]
}
