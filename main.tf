terraform {
  required_version = ">= 1.5.0"

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = ">= 5.0.0, < 7.0.0"
    }
  }
}

provider "google" {
  project = var.project_id
  region  = var.region
  zone    = var.zone
}

module "free_nginx_vm" {
  source = "./modules/free-nginx-vm"

  project_id                = var.project_id
  name                      = var.instance_name
  zone                      = var.zone
  boot_disk_size_gb         = var.boot_disk_size_gb
  assign_public_ip          = var.assign_public_ip
  network_tier              = var.network_tier
  http_source_ranges        = var.http_source_ranges
  ssh_source_ranges         = var.ssh_source_ranges
  server_name               = var.server_name
  index_html_content        = file("${path.module}/site/index.html")
  games_html_content        = file("${path.module}/site/games.html")
  upstream_proxy_url        = var.upstream_proxy_url
  city_upstream_url         = var.city_upstream_url
  whit_upstream_url         = var.whit_upstream_url
  doom_upstream_url         = var.doom_upstream_url
  games_upstream_url        = var.games_upstream_url
  books_upstream_url        = var.books_upstream_url
  openarena_upstream_url    = var.openarena_upstream_url
  opencity_upstream_url     = var.opencity_upstream_url
  openttd_upstream_url      = var.openttd_upstream_url
  ufoai_upstream_url        = var.ufoai_upstream_url
  wireguard_private_key     = var.wireguard_private_key
  wireguard_preshared_key   = var.wireguard_preshared_key
  wireguard_address         = var.wireguard_address
  wireguard_peer_public_key = var.wireguard_peer_public_key
  wireguard_peer_endpoint   = var.wireguard_peer_endpoint
  wireguard_allowed_ips     = var.wireguard_allowed_ips
}
