# =============================================================
# VARIABLES - Terraform Kubernetes local
# =============================================================
# Ces valeurs sont passées via le pipeline GitLab CI
# avec -var "nom=valeur", ou définies dans un fichier .tfvars
# pour les tests locaux.
# =============================================================

variable "registry_url" {
  description = "URL du GitLab Container Registry (ex: registry.gitlab.com)"
  type        = string
  default     = "registry.gitlab.com"
}

variable "registry_user" {
  description = "Nom d'utilisateur GitLab pour accéder au registry"
  type        = string
}

variable "registry_password" {
  description = "Token d'accès GitLab (CI_REGISTRY_PASSWORD dans le pipeline)"
  type        = string
  sensitive   = true  # Masqué dans les logs Terraform
}

variable "docker_image" {
  description = "URL complète de l'image (ex: registry.gitlab.com/groupe/tp-app)"
  type        = string
}

variable "docker_tag" {
  description = "Tag de l'image à déployer (ex: abc1234 ou latest)"
  type        = string
  default     = "latest"
}

