output "instance_id" {
  description = "Compute Engine instance ID."
  value       = google_compute_instance.nginx.instance_id
}

output "instance_name" {
  description = "Compute Engine instance name."
  value       = google_compute_instance.nginx.name
}

output "zone" {
  description = "Zone where the VM is deployed."
  value       = google_compute_instance.nginx.zone
}

output "internal_ip" {
  description = "Internal VPC IPv4 address of the VM."
  value       = google_compute_instance.nginx.network_interface[0].network_ip
}

output "external_ip" {
  description = "External public IPv4 address of the VM (null if assign_public_ip is false)."
  value       = var.assign_public_ip ? try(google_compute_instance.nginx.network_interface[0].access_config[0].nat_ip, null) : null
}

output "http_url" {
  description = "HTTP URL for the NGINX server (null if assign_public_ip is false)."
  value       = var.assign_public_ip ? "http://${try(google_compute_instance.nginx.network_interface[0].access_config[0].nat_ip, "")}" : null
}

output "ssh_command" {
  description = "gcloud SSH command (uses IAP tunnel by default)."
  value       = "gcloud compute ssh ${google_compute_instance.nginx.name} --zone=${google_compute_instance.nginx.zone} --project=${var.project_id} --tunnel-through-iap"
}
