variable "project_id" {
  description = "GCP Project ID where the Always Free VM will be created."
  type        = string
}

variable "name" {
  description = "Name of the Compute Engine VM and prefix for firewall rules."
  type        = string
  default     = "free-nginx-vm"
}

variable "zone" {
  description = "GCP zone in an Always Free eligible US region (us-central1, us-west1, or us-east1)."
  type        = string
  default     = "us-central1-a"

  validation {
    condition     = can(regex("^(us-central1|us-west1|us-east1)-[a-f]$", var.zone))
    error_message = "Zone must be in an Always Free eligible region: us-central1, us-west1, or us-east1 (e.g., us-central1-a)."
  }
}

variable "boot_image" {
  description = "OS image for the boot disk."
  type        = string
  default     = "debian-cloud/debian-12"
}

variable "boot_disk_size_gb" {
  description = "Boot disk size in GB (10 to 30 GB; Always Free allows up to 30 GB of pd-standard)."
  type        = number
  default     = 30

  validation {
    condition     = var.boot_disk_size_gb >= 10 && var.boot_disk_size_gb <= 30
    error_message = "boot_disk_size_gb must be between 10 and 30 GB to stay within Always Free pd-standard limits."
  }
}

variable "network" {
  description = "VPC network name or self_link."
  type        = string
  default     = "default"
}

variable "assign_public_ip" {
  description = "Attach an ephemeral public IPv4 address. Note: GCP charges ~$0.005/hr (~$3.65/mo) for in-use external IPv4 addresses after free trial credits."
  type        = bool
  default     = true
}

variable "network_tier" {
  description = "Network service tier for external IP (STANDARD gives 200 GB/mo free egress; PREMIUM gives 1 GB/mo)."
  type        = string
  default     = "STANDARD"

  validation {
    condition     = contains(["STANDARD", "PREMIUM"], var.network_tier)
    error_message = "network_tier must be STANDARD or PREMIUM."
  }
}

variable "enable_compute_api" {
  description = "Automatically enable compute.googleapis.com on the project."
  type        = bool
  default     = true
}

variable "http_source_ranges" {
  description = "CIDR ranges allowed to reach HTTP (80) and HTTPS (443)."
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "ssh_source_ranges" {
  description = "CIDR ranges allowed to reach SSH (22). Defaults to GCP Identity-Aware Proxy (IAP) range."
  type        = list(string)
  default     = ["35.235.240.0/20"]
}

variable "http_tag" {
  description = "Network tag applied for HTTP/HTTPS firewall rules."
  type        = string
  default     = "nginx-http-server"
}

variable "ssh_tag" {
  description = "Network tag applied for SSH firewall rules."
  type        = string
  default     = "nginx-ssh"
}

variable "enable_oslogin" {
  description = "Enable GCP OS Login for IAM-managed SSH access."
  type        = bool
  default     = true
}

variable "server_name" {
  description = "NGINX server_name directive (e.g., example.com or _ for catch-all)."
  type        = string
  default     = "_"
}

variable "index_html_content" {
  description = "HTML content to deploy to /var/www/html/index.html."
  type        = string
}

variable "games_html_content" {
  description = "HTML content to deploy to /var/www/html/games.html."
  type        = string
  default     = ""
}

variable "wireguard_private_key" {
  description = "WireGuard private key for this VM (optional; if empty, WireGuard is installed but wg0 is not configured)."
  type        = string
  sensitive   = true
  default     = ""
}

variable "wireguard_preshared_key" {
  description = "WireGuard preshared key for the peer."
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
  default     = ""
}

variable "wireguard_peer_endpoint" {
  description = "WireGuard endpoint host:port of nomad3 (e.g., 99.9.42.196:51820)."
  type        = string
  default     = ""
}

variable "wireguard_allowed_ips" {
  description = "AllowedIPs routed through wg0 (avoid 0.0.0.0/0 on cloud VMs so public SSH/HTTP stay reachable)."
  type        = string
  default     = "10.88.0.0/24, 192.168.1.0/24"
}

variable "upstream_proxy_url" {
  description = "Optional upstream URL to reverse-proxy at /; leave empty to serve static files."
  type        = string
  default     = ""
}

variable "city_upstream_url" {
  description = "Upstream URL for Takenworks City reverse-proxied at /city/ (over WireGuard)."
  type        = string
  default     = "http://192.168.1.56"
}

variable "whit_upstream_url" {
  description = "Upstream URL for Takenworks WHIT reverse-proxied at /whit/ (AWS)."
  type        = string
  default     = "http://3.140.114.96"
}

variable "doom_upstream_url" {
  description = "Upstream URL for DOOM Arcade reverse-proxied at /doom/ (over WireGuard)."
  type        = string
  default     = "http://192.168.1.64"
}

variable "games_upstream_url" {
  description = "Upstream URL for TakenWorks Games Hub reverse-proxied at /games-hub/ (over WireGuard)."
  type        = string
  default     = "http://192.168.1.63"
}

variable "books_upstream_url" {
  description = "Upstream URL for Takenworks Books reverse-proxied at /books/ (over WireGuard)."
  type        = string
  default     = "http://192.168.1.65"
}

variable "openarena_upstream_url" {
  description = "Upstream URL for OpenArena reverse-proxied at /openarena/ (over WireGuard)."
  type        = string
  default     = "http://192.168.1.66"
}

variable "opencity_upstream_url" {
  description = "Upstream URL for OpenCity reverse-proxied at /opencity/ (over WireGuard)."
  type        = string
  default     = "http://192.168.1.67"
}

variable "openttd_upstream_url" {
  description = "Upstream URL for OpenTTD reverse-proxied at /openttd/ (over WireGuard)."
  type        = string
  default     = "http://192.168.1.68"
}

variable "ufoai_upstream_url" {
  description = "Upstream URL for UFO: Alien Invasion reverse-proxied at /ufoai/ (over WireGuard)."
  type        = string
  default     = "http://192.168.1.69"
}

variable "enable_gzip" {
  description = "Enable gzip compression in NGINX."
  type        = bool
  default     = true
}

variable "labels" {
  description = "Additional labels to attach to the VM."
  type        = map(string)
  default     = {}
}

variable "extra_metadata" {
  description = "Additional instance metadata key-value pairs."
  type        = map(string)
  default     = {}
}
