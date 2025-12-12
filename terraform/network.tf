module "network" {
  count =  length(var.vpc) 
  source = "./network"
  vpc = var.vpc[count.index]
  auth = var.auth
  tags = var.tags
}
