# 1️⃣ Provider
terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0.1"
    }
  }
}

provider "docker" {}

# 2️⃣ Krijo një network që i lidh kontejnerët
resource "docker_network" "app_network" {
  name = "app_network"
}

# 3️⃣ Krijo një MySQL container
resource "docker_container" "mysql" {
  name  = "mysql-db"
  image = "mysql:latest"

  env = [
    "MYSQL_ROOT_PASSWORD=rootpassword",
    "MYSQL_DATABASE=mydb",
    "MYSQL_USER=user",
    "MYSQL_PASSWORD=password"
  ]

  ports {
    internal = 3306
    external = 3306
  }

  networks_advanced {
    name = docker_network.app_network.name
  }
}

# 4️⃣ Krijo një image për web app nga Dockerfile
resource "docker_image" "web_image" {
  name         = "terraform-web-app:latest"
  build {
    context    = "${path.module}/web"
  }
}

# 5️⃣ Krijo një container për web app
resource "docker_container" "web" {
  name  = "web-app"
  image = docker_image.web_image.name

  ports {
    internal = 80
    external = 8080
  }

  networks_advanced {
    name = docker_network.app_network.name
  }

  depends_on = [docker_container.mysql]
}
