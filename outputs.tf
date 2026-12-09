output "namespace" {
  description = "Namespace Kubernetes où AISIA est déployé."
  value       = local.ns
}

output "api_service" {
  description = "Nom du Service ClusterIP de l'API AISIA."
  value       = kubernetes_service.api.metadata[0].name
}

output "api_endpoint_internal" {
  description = "Endpoint interne cluster de l'API."
  value       = "http://${kubernetes_service.api.metadata[0].name}.${local.ns}.svc.cluster.local"
}

output "public_url" {
  description = "URL publique (si domain fourni)."
  value       = var.domain != "" ? "https://${var.domain}" : null
}

output "autoscaling" {
  description = "Bornes de scaling effectives (min/max) appliquées."
  value       = { enabled = var.enable_autoscaling, min = local.api_min, max = local.api_max, cpu_target = var.api_cpu_target }
}

output "tier" {
  description = "Tier d'exploitation appliqué."
  value       = var.tier
}

output "ollama_cloud_service" {
  description = "Nom du Service Ollama cloud GPU (port 11434) ; vide s'il est désactivé."
  value       = local.ollama_cloud_enabled ? kubernetes_service.ollama_cloud[0].metadata[0].name : ""
}

output "vllm_cloud_service" {
  description = "Nom du Service vLLM cloud GPU (port 8000, API compatible OpenAI) ; vide s'il est désactivé."
  value       = local.vllm_cloud_enabled ? kubernetes_service.vllm_cloud[0].metadata[0].name : ""
}
