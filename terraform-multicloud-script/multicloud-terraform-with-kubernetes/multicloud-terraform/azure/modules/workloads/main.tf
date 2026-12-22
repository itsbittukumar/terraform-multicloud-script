locals {
  # Web listens on an unprivileged port inside the pod; the Service maps web_port to it.
  web_container_port = 8080

  tiers = {
    web = {
      image    = var.web_image
      replicas = var.web_replicas
      port     = local.web_container_port
      env = {
        TIER_NAME = "web"
        TIER_PORT = tostring(local.web_container_port)
        UPSTREAM  = "http://app:${var.app_port}"
      }
    }
    app = {
      image    = var.app_image
      replicas = var.app_replicas
      port     = var.app_port
      env = {
        TIER_NAME = "app"
        TIER_PORT = tostring(var.app_port)
        DB_HOST   = var.db_host
        DB_PORT   = tostring(var.db_port)
      }
    }
  }
}

resource "kubernetes_namespace_v1" "this" {
  metadata {
    name = var.namespace
  }
}

resource "kubernetes_config_map_v1" "demo" {
  metadata {
    name      = "demo-app"
    namespace = kubernetes_namespace_v1.this.metadata[0].name
  }
  data = {
    "demo.py" = file("${path.module}/demo.py")
  }
}

resource "kubernetes_deployment_v1" "tier" {
  for_each = local.tiers

  metadata {
    name      = each.key
    namespace = kubernetes_namespace_v1.this.metadata[0].name
    labels    = { app = each.key }
  }

  spec {
    replicas = each.value.replicas
    selector {
      match_labels = { app = each.key }
    }
    template {
      metadata {
        labels = { app = each.key }
      }
      spec {
        topology_spread_constraint {
          max_skew           = 1
          topology_key       = "kubernetes.io/hostname"
          when_unsatisfiable = "ScheduleAnyway"
          label_selector {
            match_labels = { app = each.key }
          }
        }

        container {
          name    = each.key
          image   = each.value.image
          command = var.use_demo_app ? ["python3", "/demo/demo.py"] : null

          port {
            container_port = each.value.port
          }
          dynamic "env" {
            for_each = each.value.env
            content {
              name  = env.key
              value = env.value
            }
          }
          readiness_probe {
            http_get {
              path = var.health_check_path
              port = each.value.port
            }
            initial_delay_seconds = 5
            period_seconds        = 10
          }
          liveness_probe {
            http_get {
              path = var.health_check_path
              port = each.value.port
            }
            initial_delay_seconds = 15
            period_seconds        = 20
          }
          resources {
            requests = { cpu = "100m", memory = "128Mi" }
            limits   = { cpu = "250m", memory = "256Mi" }
          }
          security_context {
            allow_privilege_escalation = false
            run_as_non_root            = true
            run_as_user                = 1000
            capabilities {
              drop = ["ALL"]
            }
          }
          dynamic "volume_mount" {
            for_each = var.use_demo_app ? [1] : []
            content {
              name       = "demo"
              mount_path = "/demo"
              read_only  = true
            }
          }
        }

        dynamic "volume" {
          for_each = var.use_demo_app ? [1] : []
          content {
            name = "demo"
            config_map {
              name = kubernetes_config_map_v1.demo.metadata[0].name
            }
          }
        }
      }
    }
  }
}

# app: reachable only inside the cluster, as http://app:<app_port>
resource "kubernetes_service_v1" "app" {
  metadata {
    name      = "app"
    namespace = kubernetes_namespace_v1.this.metadata[0].name
  }
  spec {
    type     = "ClusterIP"
    selector = { app = "app" }
    port {
      port        = var.app_port
      target_port = tostring(var.app_port)
    }
  }
}

# web: the one public load balancer
resource "kubernetes_service_v1" "web" {
  metadata {
    name        = "web"
    namespace   = kubernetes_namespace_v1.this.metadata[0].name
    annotations = var.web_service_annotations
  }
  spec {
    type                        = "LoadBalancer"
    selector                    = { app = "web" }
    load_balancer_source_ranges = [var.allowed_cidr]
    port {
      port        = var.web_port
      target_port = tostring(local.web_container_port)
    }
  }
  wait_for_load_balancer = true
}
