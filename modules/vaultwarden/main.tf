
locals {
  namespace = "vaultwarden"
}

resource "local_file" "vaultwarden_svc_patch" {
  content = yamlencode([
    {
      op   = "replace"
      path = "/spec/loadBalancerIP"
      value = var.external_ip
    }
  ])
  filename = "${var.overlays_dir}/vaultwarden-svc.patch.yaml"
}

output "kustomization_fragment" {
  value = {
    patches = [
      {
        target = {
          kind = "Service"
          name = "vaultwarden-svc"
        }
        path = "vaultwarden-svc.patch.yaml"
      }
    ]
  }
}