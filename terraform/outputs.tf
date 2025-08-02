output "frontend_public_ip" {
  description = "Public IP address of the frontend instance"
  value       = aws_instance.frontend.public_ip
}



output "application_access" {
  description = "How to access the application"
  value       = "Application is running at http://${aws_instance.frontend.public_dns}"
}
