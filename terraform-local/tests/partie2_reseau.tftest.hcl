# Tests de la PARTIE 2 (reseau et stockage), SANS rien creer : provider Docker simule.
# Lancement : terraform test   (tous les fichiers de tests/ sont executes)

mock_provider "docker" {
  override_during = plan # valeurs simulees disponibles des le plan
  mock_data "docker_image" {
    defaults = { id = "sha256:0000000000000000000000000000000000000000000000000000000000000001" }
  }
}

mock_provider "local" {} # n'ecrit aucun fichier pendant les tests

variables {
  environment         = "dev"
  subnet              = "172.31.10.0/24"
  web_port            = 8081
  ssh_public_key_path = "tests/fixtures/id_test.pub"
}

run "noms_et_labels" {
  command = plan

  assert {
    condition     = docker_network.main.name == "net-qn-dev"
    error_message = "Le reseau doit s'appeler net-qn-dev (prefixe + environnement)."
  }
  assert {
    condition     = docker_volume.sauvegardes.name == "vol-qn-dev-sauvegardes"
    error_message = "Le volume de sauvegarde doit s'appeler vol-qn-dev-sauvegardes."
  }
  assert {
    condition     = anytrue([for l in docker_network.main.labels : l.label == "environment" && l.value == "dev"])
    error_message = "Label environment=dev manquant sur le reseau."
  }
}

run "plage_reseau" {
  command = plan

  assert {
    condition     = one(docker_network.main.ipam_config).subnet == "172.31.10.0/24"
    error_message = "Le reseau doit utiliser var.subnet."
  }
  assert {
    condition     = one(docker_network.main.ipam_config).gateway == "172.31.10.1"
    error_message = "Passerelle attendue : cidrhost(var.subnet, 1), sinon terraform plan voit une fausse derive."
  }
}

run "environnement_inconnu_refuse" {
  command = plan
  variables {
    environment = "recette"
  }
  expect_failures = [var.environment]
}

run "environnement_test" {
  command = plan
  variables {
    environment = "test"
    subnet      = "172.31.20.0/24"
    web_port    = 8082
  }

  assert {
    condition     = docker_network.main.name == "net-qn-test"
    error_message = "Nom du reseau test incorrect."
  }
  assert {
    condition     = one(docker_network.main.ipam_config).subnet == "172.31.20.0/24"
    error_message = "La plage doit decouler de l'environnement."
  }
}
