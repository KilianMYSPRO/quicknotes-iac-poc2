output "ip_address" {
  value = docker_container.this.network_data[0].ip_address
}

output "id" {
  value = docker_container.this.id
}

# Sorties lues par les tests (tests/partie3_serveurs.tftest.hcl)
output "hostname" {
  value = docker_container.this.hostname
}

output "published_port" {
  description = "Port de la VM publie (null si le serveur n'est pas expose)"
  value       = var.published_port
}

output "backup_volume" {
  value = var.backup_volume
}
