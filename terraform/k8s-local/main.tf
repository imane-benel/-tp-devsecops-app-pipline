# =============================================================
# TERRAFORM - Création des namespaces Kubernetes (Docker Desktop)
# =============================================================
# On n'utilise pas AWS ni Azure.
# Le "cluster" c'est Kubernetes intégré dans Docker Desktop.
# Terraform crée ici les NAMESPACES qui séparent
# logiquement staging et production dans le même cluster.
#
# PRÉREQUIS :
#   1. Docker Desktop installé
#   2. Kubernetes activé dans Docker Desktop :
#      Settings → Kubernetes → Enable Kubernetes → Apply
#   3. kubectl configuré (automatique avec Docker Desktop)
#   4. Terraform installé : https://developer.hashicorp.com/terraform/downloads
# =============================================================

terraform {
  required_version = ">= 1.5"
  required_providers {
    # Le provider "kubernetes" permet à Terraform de
    # créer des ressources K8s (namespaces, secrets, etc.)
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "~> 2.23"
    }
  }
}

# ---- Connexion au cluster Kubernetes local (Docker Desktop) ----
provider "kubernetes" {
  # config_path pointe vers le fichier kubeconfig local
  # Docker Desktop le crée automatiquement ici :
  config_path    = "~/.kube/config"

  # "docker-desktop" est le contexte créé par Docker Desktop
  config_context = "docker-desktop"
}

# =============================================================
# NAMESPACE STAGING
# =============================================================
# Un namespace = espace de noms isolé dans le cluster.
# Les pods staging ne voient pas les pods production.
# =============================================================
resource "kubernetes_namespace" "staging" {
  metadata {
    name = "staging"

    # Les labels permettent de filtrer/identifier le namespace
    labels = {
      environment = "staging"
      managed-by  = "terraform"
      project     = "tp-devsecops"
    }
  }
}

# =============================================================
# NAMESPACE PRODUCTION
# =============================================================
resource "kubernetes_namespace" "production" {
  metadata {
    name = "production"

    labels = {
      environment = "production"
      managed-by  = "terraform"
      project     = "tp-devsecops"
    }
  }
}

# =============================================================
# SECRET REGISTRY - STAGING
# =============================================================
# Kubernetes a besoin des credentials du GitLab Registry
# pour pouvoir télécharger (pull) l'image Docker.
# Ce secret est de type "docker-registry".
# =============================================================
resource "kubernetes_secret" "gitlab_registry_staging" {
  metadata {
    name      = "gitlab-registry-secret"
    namespace = kubernetes_namespace.staging.metadata[0].name
  }

  type = "kubernetes.io/dockerconfigjson"

  data = {
    # Terraform encode automatiquement en JSON + base64
    ".dockerconfigjson" = jsonencode({
      auths = {
        "${var.registry_url}" = {
          username = var.registry_user
          password = var.registry_password
          auth     = base64encode("${var.registry_user}:${var.registry_password}")
        }
      }
    })
  }
}

# =============================================================
# SECRET REGISTRY - PRODUCTION
# =============================================================
resource "kubernetes_secret" "gitlab_registry_production" {
  metadata {
    name      = "gitlab-registry-secret"
    namespace = kubernetes_namespace.production.metadata[0].name
  }

  type = "kubernetes.io/dockerconfigjson"

  data = {
    ".dockerconfigjson" = jsonencode({
      auths = {
        "${var.registry_url}" = {
          username = var.registry_user
          password = var.registry_password
          auth     = base64encode("${var.registry_user}:${var.registry_password}")
        }
      }
    })
  }
}
