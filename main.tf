module "strapi" {
  source       = "./modules/strapi_server"
  key_name     = "strapi-admin-key"
  ami_id       = "ami-0e2c8ccd4e0269736" # Amazon Linux 2023 (Verify for your region)
  instance_type = "t3.small"
}

output "strapi_access_url" {
  value = "http://${module.strapi.public_ip}:1337/admin"
}