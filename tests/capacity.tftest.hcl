# Terraform >= 1.7. Aucun cluster ni démon réel.
mock_provider "helm" {}
mock_provider "kubernetes" {}

variables { image_tag = "v0.0.1" }

run "no_gpu_by_default" {
  command = plan
  assert {
    condition     = length(kubernetes_deployment.ollama_cloud) == 0 && length(kubernetes_deployment.vllm_cloud) == 0
    error_message = "Aucun service d'inférence GPU ne doit être activé par défaut."
  }
}
