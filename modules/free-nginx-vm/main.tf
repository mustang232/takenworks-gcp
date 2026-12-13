terraform {
  required_version = ">= 1.5.0"

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = ">= 5.0.0, < 7.0.0"
    }
  }
}

locals {
  # Derive region from zone (e.g., "us-central1-a" -> "us-central1")
  region = join("-", slice(split("-", var.zone), 0, 2))

  # Uniform reverse-proxy routing table for Takenworks services & games
  raw_proxy_routes = [
    { path = "city", upstream = var.city_upstream_url, host_header = "$host", rewrite_html = true, websocket_long_lived = false },
    { path = "whit", upstream = var.whit_upstream_url, host_header = "$proxy_host", rewrite_html = true, websocket_long_lived = false },
    { path = "doom", upstream = var.doom_upstream_url, host_header = "$host", rewrite_html = true, websocket_long_lived = false },
    { path = "games-hub", upstream = var.games_upstream_url, host_header = "$host", rewrite_html = true, websocket_long_lived = false },
    { path = "books", upstream = var.books_upstream_url, host_header = "$host", rewrite_html = true, websocket_long_lived = false },
    { path = "openarena", upstream = var.openarena_upstream_url, host_header = "$host", rewrite_html = false, websocket_long_lived = true },
    { path = "opencity", upstream = var.opencity_upstream_url, host_header = "$host", rewrite_html = false, websocket_long_lived = true },
    { path = "openttd", upstream = var.openttd_upstream_url, host_header = "$host", rewrite_html = false, websocket_long_lived = true },
    { path = "ufoai", upstream = var.ufoai_upstream_url, host_header = "$host", rewrite_html = false, websocket_long_lived = true },
  ]
  proxy_routes = [for r in local.raw_proxy_routes : r if r.upstream != ""]

  nginx_site_conf = templatefile("${path.module}/templates/nginx-site.conf.tftpl", {
    server_name        = var.server_name
    upstream_proxy_url = var.upstream_proxy_url
    proxy_routes       = local.proxy_routes
    enable_gzip        = var.enable_gzip
  })

  wg_config = var.wireguard_private_key != "" && var.wireguard_peer_public_key != "" && var.wireguard_peer_endpoint != "" ? templatefile("${path.module}/templates/wg0.conf.tftpl", {
    private_key     = var.wireguard_private_key
    address         = var.wireguard_address
    peer_public_key = var.wireguard_peer_public_key
    preshared_key   = var.wireguard_preshared_key
    peer_endpoint   = var.wireguard_peer_endpoint
    allowed_ips     = var.wireguard_allowed_ips
  }) : ""

  startup_script = templatefile("${path.module}/templates/startup.sh.tftpl", {
    nginx_site_conf_b64 = base64encode(local.nginx_site_conf)
    index_html_b64      = base64encode(var.index_html_content)
    games_html_b64      = var.games_html_content != "" ? base64encode(var.games_html_content) : ""
    wg_config_b64       = local.wg_config != "" ? base64encode(local.wg_config) : ""
  })
}

resource "google_project_service" "compute" {
  count = var.enable_compute_api ? 1 : 0

  project            = var.project_id
  service            = "compute.googleapis.com"
  disable_on_destroy = false
}

resource "google_compute_firewall" "nginx_http" {
  name        = "${var.name}-allow-http-https"
  project     = var.project_id
  network     = var.network
  description = "Allow HTTP (80) and HTTPS (443) traffic to the NGINX VM"

  direction     = "INGRESS"
  source_ranges = var.http_source_ranges
  target_tags   = [var.http_tag]

  allow {
    protocol = "tcp"
    ports    = ["80", "443"]
  }

  depends_on = [google_project_service.compute]
}

resource "google_compute_firewall" "ssh" {
  count = length(var.ssh_source_ranges) > 0 ? 1 : 0

  name        = "${var.name}-allow-ssh"
  project     = var.project_id
  network     = var.network
  description = "Allow SSH (22) from specified CIDRs (defaults to GCP IAP)"

  direction     = "INGRESS"
  source_ranges = var.ssh_source_ranges
  target_tags   = [var.ssh_tag]

  allow {
    protocol = "tcp"
    ports    = ["22"]
  }

  depends_on = [google_project_service.compute]
}

resource "google_compute_instance" "nginx" {
  name         = var.name
  project      = var.project_id
  zone         = var.zone
  machine_type = "e2-micro"
  description  = "Always Free e2-micro NGINX server in ${local.region}"

  tags = compact([
    var.http_tag,
    length(var.ssh_source_ranges) > 0 ? var.ssh_tag : ""
  ])

  labels = merge(
    {
      managed_by = "terraform"
      tier       = "always-free"
      service    = "nginx"
    },
    var.labels
  )

  boot_disk {
    auto_delete = true

    initialize_params {
      image = var.boot_image
      size  = var.boot_disk_size_gb
      # Must be pd-standard (<= 30 GB) to remain within GCP Always Free limits.
      type = "pd-standard"
    }
  }

  network_interface {
    network = var.network

    dynamic "access_config" {
      for_each = var.assign_public_ip ? [1] : []
      content {
        # STANDARD tier includes 200 GB/month free egress vs PREMIUM's 1 GB/month.
        network_tier = var.network_tier
      }
    }
  }

  metadata = merge(
    {
      enable-oslogin = var.enable_oslogin ? "TRUE" : "FALSE"
    },
    var.extra_metadata
  )

  metadata_startup_script = local.startup_script

  shielded_instance_config {
    enable_secure_boot          = true
    enable_vtpm                 = true
    enable_integrity_monitoring = true
  }

  allow_stopping_for_update = true

  lifecycle {
    ignore_changes = [metadata["ssh-keys"]]
  }

  depends_on = [google_project_service.compute]
}
