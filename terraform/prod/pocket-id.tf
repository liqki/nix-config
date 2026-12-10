resource "pocketid_group" "admins" {
  name          = "admins"
  friendly_name = "Administrators"

  custom_claims = {
    immich_role    = "admin"
    opencloud_role = "opencloudAdmin"
  }
}

resource "pocketid_group" "users" {
  name          = "users"
  friendly_name = "Users"

  custom_claims = {
    immich_role    = "user"
    opencloud_role = "opencloudUser"
  }
}

resource "pocketid_client" "immich" {
  name = "Immich"

  callback_urls = [
    "https://immich.${var.clix_url}/auth/login",
    "https://immich.${var.clix_url}/user-settings",
    "https://immich.${var.external_url}/auth/login",
    "https://immich.${var.external_url}/user-settings",
    "app.immich:///oauth-callback"
  ]

  launch_url = "https://immich.${var.clix_url}"
}

output "immich_client_id" {
  value = pocketid_client.immich.id
}

output "immich_client_secret" {
  value     = pocketid_client.immich.client_secret
  sensitive = true
}

resource "pocketid_client" "opencloud" {
  name = "OpenCloud"

  callback_urls = [
    "https://cloud.${var.clix_url}/",
    "https://cloud.${var.clix_url}/oidc-callback.html",
    "https://cloud.${var.clix_url}/oidc-silent-redirect.html",
    "https://cloud.${var.external_url}/",
    "https://cloud.${var.external_url}/oidc-callback.html",
    "https://cloud.${var.external_url}/oidc-silent-redirect.html"
  ]

  logout_callback_urls = [
    "https://cloud.${var.clix_url}",
    "https://cloud.${var.external_url}",
  ]

  pkce_enabled = true
  is_public    = true
  launch_url   = "https://cloud.${var.clix_url}"
}

output "opencloud_client_id" {
  value = pocketid_client.opencloud.id
}

resource "pocketid_client" "opencloud-desktop" {
  name      = "OpenCloud Desktop"
  client_id = "OpenCloudDesktop"

  callback_urls = [
    "http://127.0.0.1",
    "http://localhost"
  ]

  pkce_enabled = true
  is_public    = true
}

resource "pocketid_client" "opencloud-android" {
  name      = "OpenCloud Android"
  client_id = "OpenCloudAndroid"

  callback_urls = [
    "oc://android.opencloud.eu"
  ]

  pkce_enabled = true
  is_public    = true
}

resource "pocketid_client" "anchor" {
  name = "Anchor"

  callback_urls = [
    "anchor://oidc/callback",
    "https://anchor.${var.internal_url}/api/auth/oidc/callback"
  ]

  pkce_enabled = true
  is_public    = true
  launch_url   = "https://anchor.${var.internal_url}"
}

output "anchor_client_id" {
  value = pocketid_client.anchor.id
}

resource "pocketid_client" "vaultls" {
  name = "VaulTLS"

  callback_urls = [
    "https://vaultls.${var.internal_url}/api/auth/oidc/callback"
  ]

  launch_url = "https://vaultls.${var.internal_url}"
}

output "vaultls_client_id" {
  value = pocketid_client.vaultls.id
}

output "vaultls_client_secret" {
  value     = pocketid_client.vaultls.client_secret
  sensitive = true
}
