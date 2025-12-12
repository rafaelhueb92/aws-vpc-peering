resource "aws_vpc_peering_connection" "this" {
  vpc_id        = module.network[0].vpc_id
  peer_vpc_id   = module.network[1].vpc_id
  peer_region   = var.auth.region

  depends_on = [ module.network ]

}