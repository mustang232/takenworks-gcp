variable "project_id" {
  description = "GCP Project ID."
  type        = string
}

variable "region" {
  description = "GCP region (us-central1 is Always Free eligible)."
  type        = string
  default     = "us-central1"
}

variable "zone" {
  description = "GCP zone (us-central1-a is Always Free eligible)."
  type        = string
  default     = "us-central1-a"
}

variable "instance_name" {
  description = "Name of the Compute Engine VM."
  type        = string
  default     = "free-nginx-vm"
}

variable "boot_disk_size_gb" {
  description = "Standard persistent disk size in GB (max 30 GB for Always Free)."
  type        = number
  default     = 30
}

variable "assign_public_ip" {
  description = "Attach an ephemeral public IPv4 address (note: ~$3.65/mo after free trial credits)."
  type        = bool
  default     = true
}

variable "network_tier" {
  description = "Network tier (STANDARD gives 200 GB/mo free egress)."
  type        = string
  default     = "STANDARD"
}

variable "http_source_ranges" {
  description = "CIDR ranges allowed to reach HTTP/HTTPS."
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "ssh_source_ranges" {
  description = "CIDR ranges allowed to reach SSH (defaults to GCP IAP range 35.235.240.0/20)."
  type        = list(string)
  default     = ["35.235.240.0/20"]
}

variable "server_name" {
  description = "NGINX server_name directive."
  type        = string
  default     = "takenworks.com www.takenworks.com gcp.takenworks.com nucleus.takenworks.com free-nginx-vm.takenworks.com _"
}

variable "upstream_proxy_url" {
  description = "Optional upstream URL to reverse-proxy; leave empty to serve static content."
  type        = string
  default     = ""
}

variable "city_upstream_url" {
  description = "Upstream URL for Takenworks City reverse-proxied at /city/."
  type        = string
  default     = "http://192.168.1.56"
}

variable "whit_upstream_url" {
  description = "Upstream URL for Takenworks WHIT reverse-proxied at /whit/."
  type        = string
  default     = "http://3.140.114.96"
}

variable "doom_upstream_url" {
  description = "Upstream URL for DOOM Arcade reverse-proxied at /doom/."
  type        = string
  default     = "http://192.168.1.64"
}

variable "games_upstream_url" {
  description = "Upstream URL for TakenWorks Games Hub reverse-proxied at /games-hub/."
  type        = string
  default     = "http://192.168.1.63"
}

variable "books_upstream_url" {
  description = "Upstream URL for Takenworks Books reverse-proxied at /books/."
  type        = string
  default     = "http://192.168.1.65"
}

variable "openarena_upstream_url" {
  description = "Upstream URL for OpenArena reverse-proxied at /openarena/."
  type        = string
  default     = "http://192.168.1.66"
}

variable "opencity_upstream_url" {
  description = "Upstream URL for OpenCity reverse-proxied at /opencity/."
  type        = string
  default     = "http://192.168.1.67"
}

variable "openttd_upstream_url" {
  description = "Upstream URL for OpenTTD reverse-proxied at /openttd/."
  type        = string
  default     = "http://192.168.1.68"
}

variable "ufoai_upstream_url" {
  description = "Upstream URL for UFO: Alien Invasion reverse-proxied at /ufoai/."
  type        = string
  default     = "http://192.168.1.69"
}

variable "wireguard_private_key" {
  description = "WireGuard private key for this VM."
  type        = string
  sensitive   = true
  default     = ""
}

variable "wireguard_preshared_key" {
  description = "WireGuard preshared key for the nomad3 peer."
  type        = string
  sensitive   = true
  default     = ""
}

variable "wireguard_address" {
  description = "WireGuard interface CIDR address for this VM."
  type        = string
  default     = "10.88.0.6/24"
}

variable "wireguard_peer_public_key" {
  description = "WireGuard public key of the nomad3 peer."
  type        = string
  default     = "40vgrCkvZl1xrdx9zBfZ3phT5Tyw7kWY3vOHg8M5PWI="
}

variable "wireguard_peer_endpoint" {
  description = "WireGuard endpoint host:port of nomad3."
  type        = string
  default     = "99.9.42.196:51820"
}

variable "wireguard_allowed_ips" {
  description = "AllowedIPs routed through wg0."
  type        = string
  default     = "10.88.0.0/24, 192.168.1.0/24"
}
