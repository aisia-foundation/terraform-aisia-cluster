###############################################################################
# Inférence locale GPU (Ollama, vLLM) — AISIA v6.14.50.
#
# Deployments optionnels, désactivés par défaut (image vide = absent). Ils se
# placent sur les nœuds GPU étiquetés par les modules cloud (`aisia_ollama_cloud`,
# `aisia_vllm`) et tolèrent le taint `nvidia.com/gpu`. Le device plugin NVIDIA
# (ou le GPU Operator) doit exister dans le cluster pour exposer `nvidia.com/gpu`.
# Les images ne sont PAS imposées : à épingler sur une version officielle vérifiée.
###############################################################################

locals {
  ollama_cloud_enabled = var.ollama_cloud_image != ""
  vllm_cloud_enabled   = var.vllm_cloud_image != ""
}

resource "terraform_data" "vllm_cloud_guard" {
  count = local.vllm_cloud_enabled ? 1 : 0
  input = var.vllm_cloud_model

  lifecycle {
    precondition {
      condition     = var.vllm_cloud_model != ""
      error_message = "vllm_cloud_image est renseignée : vllm_cloud_model (modèle à servir) est obligatoire."
    }
  }
}

resource "kubernetes_deployment" "ollama_cloud" {
  count = local.ollama_cloud_enabled ? 1 : 0
  metadata {
    name      = "aisia-ollama-cloud"
    namespace = local.ns
    labels    = merge(local.common_labels, { "app.kubernetes.io/name" = "aisia-ollama-cloud" })
  }
  spec {
    replicas = var.gpu_inference_replicas
    selector {
      match_labels = { "app.kubernetes.io/name" = "aisia-ollama-cloud" }
    }
    template {
      metadata {
        labels = merge(local.common_labels, { "app.kubernetes.io/name" = "aisia-ollama-cloud" })
      }
      spec {
        node_selector = var.node_selector_ollama_cloud

        toleration {
          key      = "nvidia.com/gpu"
          operator = "Exists"
          effect   = "NoSchedule"
        }

        container {
          name  = "ollama"
          image = var.ollama_cloud_image
          port {
            container_port = 11434
          }
          env {
            name  = "OLLAMA_HOST"
            value = "0.0.0.0:11434"
          }
          env {
            name  = "OLLAMA_MODELS"
            value = var.gpu_model_store_path
          }
          resources {
            limits = { "nvidia.com/gpu" = tostring(var.gpu_count_per_pod) }
          }
          volume_mount {
            name       = "models"
            mount_path = var.gpu_model_store_path
          }
        }

        # Modèles sur le disque LOCAL du nœud, jamais NFS.
        volume {
          name = "models"
          host_path {
            path = var.gpu_model_store_path
            type = "DirectoryOrCreate"
          }
        }
      }
    }
  }
}

resource "kubernetes_service" "ollama_cloud" {
  count = local.ollama_cloud_enabled ? 1 : 0
  metadata {
    name      = "aisia-ollama-cloud"
    namespace = local.ns
    labels    = local.common_labels
  }
  spec {
    selector = { "app.kubernetes.io/name" = "aisia-ollama-cloud" }
    port {
      port        = 11434
      target_port = 11434
    }
    type = "ClusterIP"
  }
}

resource "kubernetes_deployment" "vllm_cloud" {
  count = local.vllm_cloud_enabled ? 1 : 0
  metadata {
    name      = "aisia-vllm-cloud"
    namespace = local.ns
    labels    = merge(local.common_labels, { "app.kubernetes.io/name" = "aisia-vllm-cloud" })
  }
  spec {
    replicas = var.gpu_inference_replicas
    selector {
      match_labels = { "app.kubernetes.io/name" = "aisia-vllm-cloud" }
    }
    template {
      metadata {
        labels = merge(local.common_labels, { "app.kubernetes.io/name" = "aisia-vllm-cloud" })
      }
      spec {
        node_selector = var.node_selector_vllm

        toleration {
          key      = "nvidia.com/gpu"
          operator = "Exists"
          effect   = "NoSchedule"
        }

        container {
          name  = "vllm"
          image = var.vllm_cloud_image
          args = [
            "--model", var.vllm_cloud_model,
            "--tensor-parallel-size", tostring(var.gpu_count_per_pod),
            "--download-dir", var.gpu_model_store_path,
          ]
          port {
            container_port = 8000
          }
          resources {
            limits = { "nvidia.com/gpu" = tostring(var.gpu_count_per_pod) }
          }
          volume_mount {
            name       = "models"
            mount_path = var.gpu_model_store_path
          }
        }

        volume {
          name = "models"
          host_path {
            path = var.gpu_model_store_path
            type = "DirectoryOrCreate"
          }
        }
      }
    }
  }

  depends_on = [terraform_data.vllm_cloud_guard]
}

resource "kubernetes_service" "vllm_cloud" {
  count = local.vllm_cloud_enabled ? 1 : 0
  metadata {
    name      = "aisia-vllm-cloud"
    namespace = local.ns
    labels    = local.common_labels
  }
  spec {
    selector = { "app.kubernetes.io/name" = "aisia-vllm-cloud" }
    port {
      port        = 8000
      target_port = 8000
    }
    type = "ClusterIP"
  }
}
