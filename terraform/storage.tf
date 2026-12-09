# Stockage objet (ex. sauvegardes de la base). Le nom doit etre unique dans tout Azure :
# 3 a 24 caracteres, minuscules et chiffres -> suffixe aleatoire.
resource "random_string" "suffix" {
  length  = 6
  upper   = false
  special = false
}

resource "azurerm_storage_account" "main" {
  name                     = "stqn${var.environment}${random_string.suffix.result}"
  resource_group_name      = azurerm_resource_group.main.name
  location                 = azurerm_resource_group.main.location
  account_tier             = "Standard"
  account_replication_type = "LRS" # le moins cher ; GRS en prod reelle

  https_traffic_only_enabled      = true
  min_tls_version                 = "TLS1_2"
  allow_nested_items_to_be_public = false # aucun conteneur public

  tags = local.tags
}

resource "azurerm_storage_container" "sauvegardes" {
  name                  = "sauvegardes"
  storage_account_id    = azurerm_storage_account.main.id
  container_access_type = "private"
}
