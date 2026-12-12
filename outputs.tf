output "instance_name" {
  description = "Compute Engine instance name."
  value       = module.free_nginx_vm.instance_name
}

output "zone" {
  description = "Zone where the VM is deployed."
  value       = module.free_nginx_vm.zone
}

output "internal_ip" {
  description = "Internal VPC IPv4 address."
  value       = module.free_nginx_vm.internal_ip
}

output "external_ip" {
  description = "External public IPv4 address."
  value       = module.free_nginx_vm.external_ip
}

output "http_url" {
  description = "HTTP URL for the NGINX server."
  value       = module.free_nginx_vm.http_url
}

output "ssh_command" {
  description = "Command to SSH into the VM via IAP."
  value       = module.free_nginx_vm.ssh_command
}
