locals {
  hostname = yamldecode(file("${path.module}/../../charts/nginx/values.yaml")).hostname
}

resource "cloudflare_zero_trust_tunnel_cloudflared" "lab" {
  account_id = var.cloudflare_account_id
  name       = var.tunnel_name
  config_src = "cloudflare"
}

resource "cloudflare_zero_trust_tunnel_cloudflared_config" "lab" {
  account_id = var.cloudflare_account_id
  tunnel_id  = cloudflare_zero_trust_tunnel_cloudflared.lab.id
  config = {
    ingress = [
      {
        hostname = local.hostname
        service  = "http://tunnel-lab-traefik.tunnel-lab.svc.cluster.local:80"
      },
      { service = "http_status:404" }
    ]
  }
}

resource "cloudflare_dns_record" "lab" {
  zone_id = var.cloudflare_zone_id
  name    = local.hostname
  type    = "CNAME"
  content = "${cloudflare_zero_trust_tunnel_cloudflared.lab.id}.cfargotunnel.com"
  proxied = true
  ttl     = 1

  depends_on = [cloudflare_zero_trust_tunnel_cloudflared_config.lab]
}

data "cloudflare_zero_trust_tunnel_cloudflared_token" "lab" {
  account_id = var.cloudflare_account_id
  tunnel_id  = cloudflare_zero_trust_tunnel_cloudflared.lab.id
}

output "application_url" {
  value = "https://${local.hostname}"
}
