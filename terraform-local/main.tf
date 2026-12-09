locals {
  name = "${var.prefix}-${var.environment}" # ex. qn-dev
  labels = {
    environment = var.environment
    projet      = "quicknotes"
    managed_by  = "terraform"
  }
}

# Image des "serveurs" : celle du lab du jour 1, deja construite sur la VM.
# "data" = Terraform LIT une ressource existante sans la gerer (ni creation, ni destruction).
# Si elle manque : cd ~/quicknotes-iac/lab && docker compose build
data "docker_image" "server" {
  name = "lab-server:1"
}

# Equivalent du VNet + subnet Azure
resource "docker_network" "main" {
  name = "net-${local.name}"

  lifecycle {
    # Garde-fou : test.tfvars applique dans le workspace dev DETRUIRAIT dev.
    precondition {
      condition     = contains(["default", var.environment], terraform.workspace)
      error_message = "Workspace '${terraform.workspace}' different de environment='${var.environment}' : faites terraform workspace select ${var.environment}."
    }
  }

  ipam_config {
    subnet  = var.subnet
    gateway = cidrhost(var.subnet, 1) # explicite, sinon Docker le calcule et Terraform voit une "derive"
  }
  dynamic "labels" {
    for_each = local.labels
    content {
      label = labels.key
      value = labels.value
    }
  }
}

# Equivalent du compte de stockage : volume pour les sauvegardes de la base
resource "docker_volume" "sauvegardes" {
  name = "vol-${local.name}-sauvegardes"
}

module "web" {
  source = "./modules/server"

  name           = "${local.name}-web1"
  hostname       = "web1"
  role           = "web"
  image_id       = data.docker_image.server.id # dependance implicite
  network_name   = docker_network.main.name
  ssh_public_key = file(pathexpand(var.ssh_public_key_path))
  published_port = var.web_port # seul serveur expose (equivalent de l'IP publique)
  labels         = local.labels
}

module "db" {
  source = "./modules/server"

  name           = "${local.name}-db1"
  hostname       = "db1"
  role           = "db"
  image_id       = data.docker_image.server.id
  network_name   = docker_network.main.name
  ssh_public_key = file(pathexpand(var.ssh_public_key_path))
  published_port = null # pas expose
  labels         = local.labels
  backup_volume  = docker_volume.sauvegardes.name
}
