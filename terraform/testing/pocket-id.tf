resource "pocketid_group" "admins" {
  name          = "admins"
  friendly_name = "Administrators"

  custom_claims = {
    immich_role = "admin"
  }
}

resource "pocketid_group" "users" {
  name          = "users"
  friendly_name = "Users"

  custom_claims = {
    immich_role = "user"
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
