terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0.1"
    }
  }
}

provider "docker" {}

# 1. Virtual Network for local containers
resource "docker_network" "lab_net" {
  name = "vvce_iac_network"
}

# 2. Resource 1: Jenkins CI/CD Server
resource "docker_image" "jenkins" {
  name         = "jenkins/jenkins:lts"
  keep_locally = true
}

resource "docker_container" "jenkins_server" {
  image = docker_image.jenkins.image_id
  name  = "vvce-jenkins"

  ports {
    internal = 8080
    external = 8085
  }

  networks_advanced {
    name = docker_network.lab_net.name
  }
}

# 3. Resource 2: MySQL Database
resource "docker_image" "mysql" {
  name         = "mysql:8.0"
  keep_locally = true
}

resource "docker_container" "mysql_db" {
  image = docker_image.mysql.image_id
  name  = "vvce-mysql"

  env = [
    "MYSQL_ROOT_PASSWORD=vvce123",
    "MYSQL_DATABASE=devops_lab"
  ]

  ports {
    internal = 3306
    external = 3307
  }

  networks_advanced {
    name = docker_network.lab_net.name
  }
}
