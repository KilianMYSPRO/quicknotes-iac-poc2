# Tests de la PARTIE 3 (serveurs via le module). Ils echouent tant que le module n'est pas appele.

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

run "web_expose_db_cachee" {
  command = plan

  assert {
    condition     = module.web.published_port == 8081
    error_message = "web1 doit publier son port 80 sur var.web_port (equivalent de l'IP publique)."
  }
  assert {
    condition     = module.db.published_port == null
    error_message = "db1 ne doit PAS etre exposee (equivalent : pas d'IP publique)."
  }
  assert {
    condition     = module.db.backup_volume == "vol-qn-dev-sauvegardes"
    error_message = "db1 doit monter le volume de sauvegarde."
  }
  assert {
    condition     = module.web.hostname == "web1" && module.db.hostname == "db1"
    error_message = "Les noms de machine doivent etre web1 et db1 (les roles Ansible les utilisent)."
  }
}
