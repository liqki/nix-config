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
    "${var.immich_testing_url}/auth/login",
    "${var.immich_testing_url}/user-settings",
    "app.immich:///oauth-callback"
  ]

  launch_url = var.immich_testing_url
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
    "${var.opencloud_testing_url}/",
    "${var.opencloud_testing_url}/oidc-callback.html",
    "${var.opencloud_testing_url}/oidc-silent-redirect.html",
  ]

  logout_callback_urls = [
    "${var.opencloud_testing_url}",
  ]

  pkce_enabled = true
  is_public    = true
  launch_url   = var.opencloud_testing_url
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
