# main.tf

terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0.1"
    }
  }
}

# Configure the Docker provider
provider "docker" {}

# Create an isolated Docker network
resource "docker_network" "private_network" {
  name = "flask-app-network"
}

# Build the Docker image for the Flask application
resource "docker_image" "flask_app_image" {
  name         = "flask-app:latest"
  build {
    context    = "./FlaskApp"
  }
}

# Create the MySQL container
resource "docker_container" "mysql_db" {
  name  = "mysql-db"
  image = "mysql:8.0"

  # Attach the container to our private network
  networks_advanced {
    name = docker_network.private_network.name
  }

  # Set required environment variables for MySQL initialization
  env = [
    "MYSQL_ROOT_PASSWORD=${var.db_root_password}",
    "MYSQL_DATABASE=${var.db_name}",
    "MYSQL_USER=${var.db_user}",
    "MYSQL_PASSWORD=${var.db_password}"
  ]
}

# Flask App container
resource "docker_container" "flask_app" {
  name  = "flask-app-container"
  image = docker_image.flask_app_image.name

  networks_advanced {
    name = docker_network.private_network.name
  }

  volumes {
    host_path      = "${path.cwd}/configs/db_config.py"
    container_path = "/app/config/db_config.py"
    read_only      = true
  }

  ports {
    internal = 5000
    external = 5000
  }

  # Add restart policy to prevent immediate exit
  restart = "always"
  
  # Set environment variables for health check
  env = [
    "PYTHONUNBUFFERED=1"
  ]
  
  # Wait for MySQL to be ready
  healthcheck {
    test         = ["CMD", "python", "-c", "import mysql.connector; mysql.connector.connect(host='mysql-db', user='user', password='password123', database='webappdb')"]
    interval     = "10s"
    timeout      = "5s"
    start_period = "10s"
    retries      = 3
  }

  depends_on = [docker_container.mysql_db]
}