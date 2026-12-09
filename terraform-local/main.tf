# =====================================================================
#  TP3 : infrastructure QuickNotes, sans compte cloud (provider Docker)
#  FOURNI : versions.tf, variables.tf, envs/, templates/, modules/server (complet)
#  A ECRIRE : les TODO ci-dessous, puis activer outputs.tf et inventory.tf
#  Les noms de ressources sont IMPOSES : terraform test les verifie.
#  Le meme projet sur Azure est dans ../terraform (a comparer, partie 4).
#  Correspondance cloud -> local :
#    VNet + subnet -> docker_network     compte de stockage -> docker_volume
#    VM -> module server (conteneur Ubuntu systemd + SSH)
#    IP publique de web1 -> port 80 publie sur la VM (web_port)
# =====================================================================

locals {
  name = "${var.prefix}-${var.environment}" # ex. qn-dev
  labels = {
    environment = var.environment
    projet      = "quicknotes"
    managed_by  = "terraform"
  }
}

# Image des "serveurs" : celle du lab du jour 1, deja construite sur la VM.
# "data" = Terraform LIT une ressource existante sans la gerer.
data "docker_image" "server" {
  name = "lab-server:1"
}

# TODO 2.1 : resource "docker_volume" "sauvegardes"   name = "vol-${local.name}-sauvegardes"   (partie 2)

# TODO 2.2 : resource "docker_network" "main"   (partie 2)
#   name = "net-${local.name}"
#   bloc ipam_config { subnet = var.subnet, gateway = cidrhost(var.subnet, 1) }
#   bloc lifecycle { precondition { ... } } : le garde-fou (indice dans le TP3)
#     condition = contains(["default", var.environment], terraform.workspace)
#   bloc dynamic "labels" sur local.labels (indice dans le TP3)

# TODO 3.1 : module "web" { source = "./modules/server" ... }   (partie 3)
#   name = "${local.name}-web1", hostname = "web1", role = "web"
#   image_id       = data.docker_image.server.id
#   network_name   = (nom du reseau ci-dessus)
#   ssh_public_key = file(pathexpand(var.ssh_public_key_path))
#   published_port = var.web_port
#   labels         = local.labels
#
# TODO 3.2 : module "db" : MEMES arguments que web, sauf name "${local.name}-db1", hostname "db1", role "db",
#   published_port = null, backup_volume = (nom du volume)
