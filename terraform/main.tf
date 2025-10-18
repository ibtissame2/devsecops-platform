resource "kubernetes_namespace" "devsecops" {
  metadata {
    name = "devsecops-terraform"
  }
}

resource "kubernetes_deployment" "app" {
  metadata {
    name      = "sample-app"
    namespace = kubernetes_namespace.devsecops.metadata[0].name
  }

  spec {
    replicas = 3

    selector {
      match_labels = {
        app = "sample-app"
      }
    }

    template {
      metadata {
        labels = {
          app = "sample-app"
        }
      }

      spec {
        container {
          name  = "app"
          image = "nginx:alpine"

          port {
            container_port = 80
          }

          resources {
            limits = {
              cpu    = "500m"
              memory = "512Mi"
            }
            requests = {
              cpu    = "250m"
              memory = "256Mi"
            }
          }
        }
      }
    }
  }
}

resource "kubernetes_service" "app" {
  metadata {
    name      = "sample-app-service"
    namespace = kubernetes_namespace.devsecops.metadata[0].name
  }

  spec {
    selector = {
      app = "sample-app"
    }

    port {
      port        = 80
      target_port = 80
      node_port   = 30080
    }

    type = "NodePort"
  }
}
