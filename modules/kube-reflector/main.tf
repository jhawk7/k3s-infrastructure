locals {
  namespace = "default"
}

resource "kubernetes_secret_v1" "docker_registry" {
  depends_on = [ kubernetes_namespace_v1.reflector ]
  metadata {
    name      = "${local.namespace}-registry-credentials"
    namespace = local.namespace
    annotations = {
      "reflector.v1.k8s.emberstack.com/reflection-allowed" = "true",
      "reflector.v1.k8s.emberstack.com/reflection-allowed-namespaces" = "excalidraw"
    }
  }

  # Use the specific Kubernetes type for registry credentials
  type = "kubernetes.io/dockerconfigjson"
  data = {
    ".dockerconfigjson" = file("${path.root}/manifests/overlays/env_files/.docker-config.json")
  }
}

resource "helm_release" "kube_reflector" {
  depends_on = [ kubernetes_secret_v1.docker_registry ]
  name       = "kube-reflector"
  repository = "oci://ghcr.io/emberstack/helm-charts"
  chart      = "reflector"
  namespace  = local.namespace

  values = [
    yamlencode({
      imagePullSecrets = [
        { name = "${local.namespace}-registry-credentials" }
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