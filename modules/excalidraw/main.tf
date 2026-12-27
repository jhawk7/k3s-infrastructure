
locals {
  namespace = "excalidraw"
}

resource "local_file" "excalidraw_svc_patch" {
  content = yamlencode([
    {
      op   = "replace"
      path = "/spec/loadBalancerIP"
      value = var.external_ip
    }
  ])
  filename = "${var.overlays_dir}/excalidraw-svc.patch.yaml"
}

output "kustomization_fragment" {
  value = {
    patches = [
      {
        target = {
          kind = "Service"
          name = "excalidraw-svc"
        }
        path = "excalidraw-svc.patch.yaml"
      }
    ]
  }
}