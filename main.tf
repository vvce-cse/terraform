terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0.1"
    }
  }
}

provider "docker" {}

# 1. Pull the Nginx image
resource "docker_image" "nginx" {
  name         = "nginx:alpine"
  keep_locally = false
}

# 2. Provision a virtual network
resource "docker_network" "lab_net" {
  name = "vvce_iac_network"
}

# 3. Provision a web server container attached to the network
resource "docker_container" "web_server" {
  image = docker_image.nginx.image_id
  name  = "vvce-web-server"

  ports {
    internal = 80
    external = 8081
  }

  networks_advanced {
    name = docker_network.lab_net.name
  }
}