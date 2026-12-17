<!-- GENERATED:09_publications:start -->
<!--
  GÉNÉRÉ — ne pas éditer à la main.
  Source: scripts/generate/09_publications.py
  Régénérer: python3 scripts/aisia.py regen
  Gate deploy: python3 scripts/release/deploy.py <ver> --mode docs
-->

# terraform-aisia-cluster

> **v6.14.52** — module cœur — déployer AISIA sur Kubernetes existant

## Cœur d'AISIA (identité produit)

**AISIA** signifie **Artificial Intelligence Smart Integration Architecture**.

AISIA est le **chef d'orchestre IA local-first** en **SaaS, BaaS et PaaS** : une requête entre, le meilleur modèle (local ou cloud) exécute, la réponse sort traçable et gouvernée. Déploiement Terraform sur AWS, Azure, Google Cloud, OVH ou Scaleway — ou instance opérée.

**Fonction première** : orchestrer chaque requête IA en **local-first** (Ollama sur cluster)
puis cloud si nécessaire — via `BanditRouter`, pas un simple reverse-proxy.

**Différenciation** : orchestration local-first — pas un proxy LLM stateless, et pas un proxy d'adresses IP. Le nombre de modèles du tableau est un catalogue daté, pas le nombre de modèles utilisables.

| vs proxy LLM | AISIA |
|--------------|-------|
| 1 provider fixe | **174** moteurs IA |
| Catalogue modèles | **7551** modèles en référence (sans doublon, cloud et local) |
| Modèles locaux configurés (`enabled: true`) | **26** / 103 catalogués |
| Stateless | Qdrant + audit AI Act + multi-tenant |
| SaaS opaque | Déployable Swarm/K8s |

Documentation : [aisia.fr/docs](https://aisia.fr/docs)

Pages publiques : [passerelle IA](https://aisia.fr/passerelle-ia) ·
[proxy LLM](https://aisia.fr/proxy-llm) ·
[comparatif des passerelles](https://aisia.fr/comparatifs/passerelles-llm) ·
[alternative à OpenRouter](https://aisia.fr/alternatives/openrouter) ·
[Claude Code, Cursor, VS Code](https://aisia.fr/integrations/claude-code-cursor-vscode) ·
[produit](https://aisia.fr/produit) ·
[tarifs](https://aisia.fr/pricing) ·
[API](https://aisia.fr/docs/api) ·
[MCP](https://aisia.fr/mcp)

AISIA n'a pas d'organisation sur Hugging Face. Le monolithe produit n'est pas un dépôt public.

```mermaid
flowchart LR
  App[Application] --> AISIA[AISIA orchestration]
  AISIA --> Local[Ollama local]
  AISIA --> Cloud[Providers cloud]
```


---
<!-- GENERATED:09_publications:end -->

## À propos d'AISIA

AISIA = orchestration d'IA **souveraine, local-first, multi-providers**. Elle route
chaque requête IA vers le meilleur modèle (cloud **ou** local) au meilleur coût,
sans lock-in, en gardant la maîtrise des données (RGPD/EU AI Act). **Problèmes
résolus** : coûts LLM (routage cost-aware + modèles locaux), lock-in
(providers unifiés + fallback), souveraineté (on-prem/cloud souverain, audit),
fiabilité (HA), multi-tenant (SaaS/BaaS/PaaS). **Ce module déploie** la plateforme ;
le provider [`AISIA/aisia`](https://app.terraform.io/app/AISIA/registry/providers/private/AISIA/aisia) la **gère**.

> ℹ️ AISIA est une solution **propriétaire** (brevet / dépôt INPI). Ce module documente
> **comment déployer/exploiter** la plateforme, pas son architecture interne ni sa conception.

Publié sur le Terraform Registry sous `aisia-foundation/cluster/aisia`.

## Usage

```hcl
module "aisia" {
  source  = "aisia-foundation/cluster/aisia"
  version = "6.14.52"

  image_tag          = "v6.14.52"
  domain             = "client.aisia.fr"
  tier               = "saas"     # free | saas | baas | paas
  enable_autoscaling = true
  enable_tls         = true
}
```

Voir [`examples/basic`](./examples/basic) pour un exemple complet.

## Tiers & scalabilité

Le `tier` dérive les bornes HPA par défaut (surcharge possible via
`api_replicas_min/max`) :

| tier | min | max |
|------|-----|-----|
| free | 1 | 2 |
| saas | 2 | 6 |
| baas | 2 | 10 |
| paas | 3 | 20 |

## Inputs

| Nom | Type | Défaut | Description |
|-----|------|--------|-------------|
| `image_tag` | string | — (requis) | Tag d'image AISIA (ex. `v6.14.52`) |
| `namespace` | string | `aisia` | Namespace cible |
| `create_namespace` | bool | `true` | Créer le namespace |
| `image_registry` | string | `registry.aisia.fr` | Registry des images |
| `domain` | string | `""` | Domaine public (vide = pas d'Ingress) |
| `tier` | string | `saas` | `free`/`saas`/`baas`/`paas` |
| `enable_autoscaling` | bool | `true` | HPA sur l'API |
| `api_replicas_min/max` | number | dérivé du tier | Bornes HPA |
| `api_cpu_target` | number | `70` | Cible CPU % autoscaling |
| `enable_tls` | bool | `true` | TLS via cert-manager |
| `cluster_issuer` | string | `letsencrypt-prod` | ClusterIssuer cert-manager |
| `backup_schedule` | string | `0 3 * * *` | Cron backups (vide = off) |
| `storage_class` | string | `""` | StorageClass des PV |
| `extra_env` | map(string) | `{}` | Env supplémentaires API |
| `ollama_cloud_image` | string | `""` | Image Ollama du service cloud GPU (à épingler sur une version officielle) ; vide = absent |
| `vllm_cloud_image` | string | `""` | Image vLLM du service cloud GPU (à épingler) ; vide = absent |
| `vllm_cloud_model` | string | `""` | Modèle à poids ouverts servi par vLLM (obligatoire si `vllm_cloud_image`) |
| `gpu_model_store_path` | string | `/var/lib/aisia/models` | Magasin de modèles sur les nœuds GPU (disque local, jamais NFS) |
| `gpu_count_per_pod` | number | `1` | GPUs par pod d'inférence (`nvidia.com/gpu`, `--tensor-parallel-size`) |
| `gpu_inference_replicas` | number | `1` | Réplicas des Deployments d'inférence GPU |
| `node_selector_ollama_cloud` | map(string) | `{ aisia_ollama_cloud = "yes" }` | nodeSelector Ollama cloud (Scaleway : `aisia.fr/ollama-cloud`) |
| `node_selector_vllm` | map(string) | `{ aisia_vllm = "yes" }` | nodeSelector vLLM cloud (Scaleway : `aisia.fr/vllm`) |

## Outputs

| Nom | Description |
|-----|-------------|
| `namespace` | Namespace de déploiement |
| `api_service` | Nom du Service API |
| `api_endpoint_internal` | Endpoint interne cluster |
| `public_url` | URL publique (si `domain`) |
| `autoscaling` | Bornes de scaling effectives |
| `tier` | Tier appliqué |
| `ollama_cloud_service` | Service Ollama cloud GPU (vide si désactivé) |
| `vllm_cloud_service` | Service vLLM cloud GPU (vide si désactivé) |

## Inférence locale GPU (v6.14.50)

Deployments **optionnels** (désactivés par défaut) pour les modèles à poids ouverts sur les nœuds GPU provisionnés par les modules cloud (`gpu_pools`) : `ollama_cloud_image` et/ou `vllm_cloud_image` créent un Deployment et un Service, placés par `node_selector_ollama_cloud` / `node_selector_vllm` (étiquettes `aisia_ollama_cloud`, `aisia_vllm` ; Scaleway : `aisia.fr/ollama-cloud`, `aisia.fr/vllm`), avec tolérance du taint `nvidia.com/gpu` et limite `nvidia.com/gpu = gpu_count_per_pod`. Les modèles sont lus en hostPath sur le disque local du nœud, jamais NFS. Transmettre le profil matériel avec `extra_env = module.<cloud>.aisia_env` (`AISIA_HARDWARE_PROFILE`). Quand un service est créé, le module pose lui-même `OLLAMA_CLOUD_HOST` / `VLLM_CLOUD_URL` / `VLLM_CLOUD_MODEL` sur l'application (tier « cloud » du routage local-first, lu seulement s'il répond ; sans service, aucune variable). Le device plugin NVIDIA (ou GPU Operator) doit exister dans le cluster ; les images ne sont pas imposées. Non prouvé sans déploiement réel : exposition effective de `nvidia.com/gpu` et démarrage de vLLM.

## Prérequis

- Cluster Kubernetes ≥ 1.27 + kubeconfig.
- `cert-manager` (si `enable_tls`) avec un `ClusterIssuer`.
- Un Ingress controller (nginx) si `domain` fourni.

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.5.0 |
| kubernetes | >= 2.27.0 |
| helm | >= 2.13.0 |

## Licence

MPL-2.0 — voir [LICENSE](./LICENSE).

## Référence des variables & sorties (auto-générée)

<!-- BEGIN_TF_DOCS -->
### Inputs (parité `variables.tf`)

| Name | Type | Default | Description |
|------|------|---------|-------------|
| `namespace` | `string` | `"aisia"` | Namespace Kubernetes cible (créé si create_namespace=true). |
| `create_namespace` | `bool` | `true` | Créer le namespace (false si géré ailleurs). |
| `image_registry` | `string` | `"registry.aisia.fr"` | Registry des images AISIA (ex. registry.aisia.fr ou ghcr.io/aisia). |
| `image_tag` | `string` | `—` | Tag d'image AISIA à déployer (ex. v6.14.52). |
| `domain` | `string` | `""` | Domaine public de l'instance (ex. client.aisia.fr). Vide = pas d'Ingress. |
| `tier` | `string` | `"saas"` | Tier d'exploitation : free | saas | baas | paas. Pilote les valeurs par défaut de scaling/ressources. |
| `api_replicas_min` | `number` | `null` | Replicas min de l'API (HPA). null = dérivé du tier. |
| `api_replicas_max` | `number` | `null` | Replicas max de l'API (HPA). null = dérivé du tier. |
| `api_cpu_target` | `number` | `70` | Cible d'utilisation CPU (%) pour l'autoscaling de l'API. |
| `enable_autoscaling` | `bool` | `true` | Activer le HPA (Horizontal Pod Autoscaler) sur l'API + le bot. |
| `enable_tls` | `bool` | `true` | Provisionner un certificat TLS via cert-manager (ClusterIssuer requis). |
| `cluster_issuer` | `string` | `"letsencrypt-prod"` | Nom du ClusterIssuer cert-manager (ex. letsencrypt-prod). |
| `backup_schedule` | `string` | `"0 3 * * *"` | Cron des backups CrateDB/Qdrant/Redis vers le stockage objet. Vide = désactivé. |
| `storage_class` | `string` | `""` | StorageClass pour les volumes persistants (CrateDB/Qdrant/Redis). Vide = défaut du cluster. |
| `extra_env` | `map(string)` | `{}` | Variables d'environnement supplémentaires injectées dans l'API. |
| `ollama_cloud_image` | `string` | `""` | Image Ollama du Deployment cloud GPU (à épingler sur une version officielle vérifiée). Vide = absent. |
| `vllm_cloud_image` | `string` | `""` | Image vLLM (API compatible OpenAI) du Deployment cloud GPU, à épingler sur une version officielle vérifiée. Vide = absent. |
| `vllm_cloud_model` | `string` | `""` | Modèle à poids ouverts servi par vLLM (identifiant du dépôt de modèles). Obligatoire si vllm_cloud_image est renseignée. |
| `gpu_count_per_pod` | `number` | `1` | GPUs demandés par pod d'inférence (nvidia.com/gpu) ; vLLM l'utilise aussi en --tensor-parallel-size. Au plus le nombre de GPU du nœud (profil <classe>-x<n>). |
| `gpu_inference_replicas` | `number` | `1` | Nombre de réplicas des Deployments d'inférence GPU. |
| `gpu_model_store_path` | `string` | `"/var/lib/aisia/models"` | Chemin du magasin de modèles sur les nœuds GPU : disque LOCAL du nœud (hostPath), jamais NFS. |
| `node_selector_ollama_cloud` | `map(string)` | `{ aisia_ollama_cloud = "yes" }` | nodeSelector du Deployment Ollama cloud. Défaut : étiquette des modules cloud ; Scaleway Kapsule utilise la clé aisia.fr/ollama-cloud. |
| `node_selector_vllm` | `map(string)` | `{ aisia_vllm = "yes" }` | nodeSelector du Deployment vLLM cloud. Défaut : étiquette des modules cloud ; Scaleway Kapsule utilise la clé aisia.fr/vllm. |

### Outputs (parité `outputs.tf`)

| Name | Description |
|------|-------------|
| `namespace` | Namespace Kubernetes où AISIA est déployé. |
| `api_service` | Nom du Service ClusterIP de l'API AISIA. |
| `api_endpoint_internal` | Endpoint interne cluster de l'API. |
| `public_url` | URL publique (si domain fourni). |
| `autoscaling` | Bornes de scaling effectives (min/max) appliquées. |
| `tier` | Tier d'exploitation appliqué. |
| `ollama_cloud_service` | Nom du Service Ollama cloud GPU (port 11434) ; vide s'il est désactivé. |
| `vllm_cloud_service` | Nom du Service vLLM cloud GPU (port 8000, API compatible OpenAI) ; vide s'il est désactivé. |
<!-- END_TF_DOCS -->

<!-- TF-MODULE-DOCS:09_publications -->
## Documentation AISIA

- **Documentation produit** : [aisia.fr/docs](https://aisia.fr/docs)
- **Référence API** : [aisia.fr/docs/api](https://aisia.fr/docs/api)
- **Provider Terraform** : [aisia-foundation/aisia](https://registry.terraform.io/providers/aisia-foundation/aisia/latest/docs)
- **Guide d'implémentation** : [getting-started](https://registry.terraform.io/providers/aisia-foundation/aisia/latest/docs/guides/getting-started)
- **Version du module** : **v6.14.52**

<!-- TF-REGISTRY-STATUS -->
## Version et registre public

Cette page documente la version **v6.14.52**, commune au provider et aux modules. La page du registre indique la dernière version publiée.

| Artefact | Registre public |
|----------|-----------------|
| Provider `aisia-foundation/aisia` | [page du registre](https://registry.terraform.io/providers/aisia-foundation/aisia/latest/docs) |
| Module `terraform-aisia-cluster` (`aisia-foundation/cluster/aisia`) | [page du registre](https://registry.terraform.io/modules/aisia-foundation/cluster/aisia/latest) |
| Module `terraform-aisia-swarm` (`aisia-foundation/swarm/aisia`) | [page du registre](https://registry.terraform.io/modules/aisia-foundation/swarm/aisia/latest) |
| Module `terraform-aws-aisia` (`aisia-foundation/aisia/aws`) | [page du registre](https://registry.terraform.io/modules/aisia-foundation/aisia/aws/latest) |
| Module `terraform-azure-aisia` (`aisia-foundation/aisia/azure`) | [page du registre](https://registry.terraform.io/modules/aisia-foundation/aisia/azure/latest) |
| Module `terraform-google-aisia` (`aisia-foundation/aisia/google`) | [page du registre](https://registry.terraform.io/modules/aisia-foundation/aisia/google/latest) |
| Module `terraform-ovh-aisia` (`aisia-foundation/aisia/ovh`) | [page du registre](https://registry.terraform.io/modules/aisia-foundation/aisia/ovh/latest) |
| Module `terraform-scaleway-aisia` (`aisia-foundation/aisia/scaleway`) | [page du registre](https://registry.terraform.io/modules/aisia-foundation/aisia/scaleway/latest) |

Une version publiée ne dit pas que le produit est complet.

**Niveau de preuve** : seuls `terraform validate` et `terraform plan` sont visés par la preuve ; **aucun `apply` réel** n'a été exécuté sur un cloud (un `apply` sur AWS, Azure et Google est décidé depuis le 2026-11-30 et attend les comptes et le plafond de dépense du fondateur). Preuve reproductible : `scripts/ops/terraform_plan_proof.py --execute` (rapport daté par exemple de module ; un `plan` non rejoué ou qui exige des identifiants reste NON TESTÉ ou ÉCHOUÉ, jamais présenté comme réussi).

