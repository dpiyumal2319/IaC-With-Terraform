output "app_url" {
  description = "The URL of the running Flask web application."
  value       = "http://localhost:${docker_container.flask_app.ports[0].external}"
}