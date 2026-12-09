# Tests de la PARTIE 4 (inventaire Ansible genere par Terraform).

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

override_resource {
  target          = module.web.docker_container.this
  override_during = plan
  values = {
    network_data = [{ ip_address = "172.31.10.2", network_name = "net-qn-dev", gateway = "172.31.10.1", ip_prefix_length = 24, global_ipv6_address = "", global_ipv6_prefix_length = 0, ipv6_gateway = "", mac_address = "" }]
  }
}
override_resource {
  target          = module.db.docker_container.this
  override_during = plan
  values = {
    network_data = [{ ip_address = "172.31.10.3", network_name = "net-qn-dev", gateway = "172.31.10.1", ip_prefix_length = 24, global_ipv6_address = "", global_ipv6_prefix_length = 0, ipv6_gateway = "", mac_address = "" }]
  }
}

run "inventaire_ansible" {
  command = plan

  assert {
    condition     = endswith(local_file.inventaire.filename, "ansible/inventories/dev/hosts-local.yml")
    error_message = "Chemin d'inventaire inattendu : ${local_file.inventaire.filename}"
  }
  assert {
    condition     = yamldecode(local_file.inventaire.content).all.children.web.hosts.web1.ansible_host == "172.31.10.2"
    error_message = "web1 doit etre joint par l'IP de son conteneur."
  }
  assert {
    condition     = strcontains(local_file.inventaire.content, "ansible_host: 172.31.10.3") && strcontains(local_file.inventaire.content, "student@172.31.10.2")
    error_message = "db1 doit etre jointe par son IP, en rebond par web1."
  }
}
