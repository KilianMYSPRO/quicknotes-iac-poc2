# --- Partie 3 : supprimez la ligne "/*" et la ligne "*/" de CE bloc (apres avoir ecrit les modules web et db) ---
/*
output "web_ip" {
  value = module.web.ip_address
}

output "db_ip" {
  value = module.db.ip_address
}

output "url" {
  description = "Depuis le navigateur : http://<IP de votre VM>:<web_port>"
  value       = "http://localhost:${var.web_port}"
}

output "ssh_db" {
  description = "Rebond par web1, comme sur Azure"
  value       = "ssh -J student@${module.web.ip_address} student@${module.db.ip_address}"
}
*/

# --- Partie 4 : supprimez la ligne "/*" et la ligne "*/" de CE bloc (en meme temps que dans inventory.tf) ---
/*
output "inventaire_ansible" {
  value = abspath(local_file.inventaire.filename)
}
*/
