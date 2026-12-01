resource "kubernetes_namespace_v1" "lab" {
  metadata {
    name = "tunnel-lab"
  }

  # Stop the lab's pods before deleting their Cloudflare tunnel.
  depends_on = [cloudflare_zero_trust_tunnel_cloudflared.lab]
}

resource "kubernetes_secret_v1" "cloudflared" {
  metadata {
    name      = "cloudflared-token"
    namespace = kubernetes_namespace_v1.lab.metadata[0].name
  }
  type = "Opaque"
  data = {
    token = sensitive(data.cloudflare_zero_trust_tunnel_cloudflared_token.lab.token)
  }
}
