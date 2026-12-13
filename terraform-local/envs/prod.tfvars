# PROD : uniquement terraform plan dans ce cours (comme en entreprise : apply reserve a la CI / a l'equipe d'exploitation)
environment = "prod"
subnet      = "172.31.30.0/24"
web_port    = 8083
