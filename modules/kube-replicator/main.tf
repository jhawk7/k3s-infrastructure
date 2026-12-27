locals {
  namespace = "kube-system"
}

resource "kubernetes_secret_v1" "docker_registry" {
  metadata {
    name      = "docker-registry-credentials"
    namespace = local.namespace
    annotations = {
      "replicator.v1.mittwald.de/replicate-to" = ".*"
    }
  }

  # Use the specific Kubernetes type for registry credentials
  type = "kubernetes.io/dockerconfigjson"
  data = {
    ".dockerconfigjson" = file("${path.root}/manifests/overlays/env_files/.docker-config.json")
  }
}

resource "helm_release" "kube_replicator" {
  depends_on = [ kubernetes_secret_v1.docker_registry ]
  name       = "kube-replicator"
  repository = "https://helm.mittwald.de"
  chart      = "kubernetes-replicator"
  namespace  = local.namespace

  values = [
    yamlencode({
      pushAllowedSourceNamespaces: ["kube-system"]
      imagePullSecrets = [
        { name = "docker-registry-credentials" }
      ]
      nodeSelector = {
        type = "controller"
      }
      tolerations = [
        {
          key = "type"
          operator = "Equal"
          value = "controller"
          effect = "NoSchedule"
        }
      ] 
    })
  ]
}