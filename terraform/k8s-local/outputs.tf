# =============================================================
# OUTPUTS - Affichés après terraform apply
# =============================================================

output "staging_namespace" {
  description = "Namespace Kubernetes staging créé"
  value       = kubernetes_namespace.staging.metadata[0].name
}

output "production_namespace" {
  description = "Namespace Kubernetes production créé"
  value       = kubernetes_namespace.production.metadata[0].name
}

output "instructions" {
  description = "Commandes utiles après apply"
  value       = <<-EOT
    ✅ Namespaces créés !

    Vérifier les namespaces :
      kubectl get namespaces

    Voir les secrets de registry :
      kubectl get secrets -n staging
      kubectl get secrets -n production

    Déployer l'application (staging) :
      kubectl apply -f k8s/staging/

    Déployer l'application (production) :
      kubectl apply -f k8s/production/

    Voir les pods :
      kubectl get pods -n staging
      kubectl get pods -n production
  EOT
}
