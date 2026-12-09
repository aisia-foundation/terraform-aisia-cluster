###############################################################################
# terraform-aisia-cluster — variables d'entrée
# Déploie la stack AISIA sur un cluster Kubernetes existant (cloud-agnostique).
###############################################################################

variable "namespace" {
  description = "Namespace Kubernetes cible (créé si create_namespace=true)."
  type        = string
  default     = "aisia"
}

variable "create_namespace" {
  description = "Créer le namespace (false si géré ailleurs)."
  type        = bool
  default     = true
}

variable "image_registry" {
  description = "Registry des images AISIA (ex. registry.aisia.fr ou ghcr.io/aisia)."
  type        = string
  default     = "registry.aisia.fr"
}

variable "image_tag" {
  description = "Tag d'image AISIA à déployer (ex. v6.14.50)."
  type        = string
}

variable "domain" {
  description = "Domaine public de l'instance (ex. client.aisia.fr). Vide = pas d'Ingress."
  type        = string
  default     = ""
}

variable "tier" {
  description = "Tier d'exploitation : free | saas | baas | paas. Pilote les valeurs par défaut de scaling/ressources."
  type        = string
  default     = "saas"
  validation {
    condition     = contains(["free", "saas", "baas", "paas"], var.tier)
    error_message = "tier doit être l'un de : free, saas, baas, paas."
  }
}

variable "api_replicas_min" {
  description = "Replicas min de l'API (HPA). null = dérivé du tier."
  type        = number
  default     = null
}

variable "api_replicas_max" {
  description = "Replicas max de l'API (HPA). null = dérivé du tier."
  type        = number
  default     = null
}

variable "api_cpu_target" {
  description = "Cible d'utilisation CPU (%) pour l'autoscaling de l'API."
  type        = number
  default     = 70
}

variable "enable_autoscaling" {
  description = "Activer le HPA (Horizontal Pod Autoscaler) sur l'API + le bot."
  type        = bool
  default     = true
}

variable "enable_tls" {
  description = "Provisionner un certificat TLS via cert-manager (ClusterIssuer requis)."
  type        = bool
  default     = true
}

variable "cluster_issuer" {
  description = "Nom du ClusterIssuer cert-manager (ex. letsencrypt-prod)."
  type        = string
  default     = "letsencrypt-prod"
}

variable "backup_schedule" {
  description = "Cron des backups CrateDB/Qdrant/Redis vers le stockage objet. Vide = désactivé."
  type        = string
  default     = "0 3 * * *"
}

variable "storage_class" {
  description = "StorageClass pour les volumes persistants (CrateDB/Qdrant/Redis). Vide = défaut du cluster."
  type        = string
  default     = ""
}

variable "extra_env" {
  description = "Variables d'environnement supplémentaires injectées dans l'API."
  type        = map(string)
  default     = {}
}

# Dérive les bornes de scaling par tier si non fournies explicitement.
locals {
  tier_scaling = {
    free = { min = 1, max = 2 }
    saas = { min = 2, max = 6 }
    baas = { min = 2, max = 10 }
    paas = { min = 3, max = 20 }
  }
  api_min = coalesce(var.api_replicas_min, local.tier_scaling[var.tier].min)
  api_max = coalesce(var.api_replicas_max, local.tier_scaling[var.tier].max)
}

# --------------------------------------------------------------------------- #
# Inférence locale GPU (Ollama, vLLM) — v6.14.50                               #
# --------------------------------------------------------------------------- #

variable "ollama_cloud_image" {
  description = "Image Ollama du Deployment cloud GPU (à épingler sur une version officielle vérifiée). Vide = absent."
  type        = string
  default     = ""
}

variable "vllm_cloud_image" {
  description = "Image vLLM (API compatible OpenAI) du Deployment cloud GPU, à épingler sur une version officielle vérifiée. Vide = absent."
  type        = string
  default     = ""
}

variable "vllm_cloud_model" {
  description = "Modèle à poids ouverts servi par vLLM (identifiant du dépôt de modèles). Obligatoire si vllm_cloud_image est renseignée."
  type        = string
  default     = ""
}

variable "gpu_count_per_pod" {
  description = "GPUs demandés par pod d'inférence (nvidia.com/gpu) ; vLLM l'utilise aussi en --tensor-parallel-size. Au plus le nombre de GPU du nœud (profil <classe>-x<n>)."
  type        = number
  default     = 1
}

variable "gpu_inference_replicas" {
  description = "Nombre de réplicas des Deployments d'inférence GPU."
  type        = number
  default     = 1
}

variable "gpu_model_store_path" {
  description = "Chemin du magasin de modèles sur les nœuds GPU : disque LOCAL du nœud (hostPath), jamais NFS."
  type        = string
  default     = "/var/lib/aisia/models"
}

variable "node_selector_ollama_cloud" {
  description = "nodeSelector du Deployment Ollama cloud. Défaut : étiquette des modules cloud ; Scaleway Kapsule utilise la clé aisia.fr/ollama-cloud."
  type        = map(string)
  default     = { aisia_ollama_cloud = "yes" }
}

variable "node_selector_vllm" {
  description = "nodeSelector du Deployment vLLM cloud. Défaut : étiquette des modules cloud ; Scaleway Kapsule utilise la clé aisia.fr/vllm."
  type        = map(string)
  default     = { aisia_vllm = "yes" }
}
