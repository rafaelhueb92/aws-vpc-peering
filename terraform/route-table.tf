resource "aws_route" "public_to_peering_vpc" {
  route_table_id              =  module.network[0].public_route_table_id
  destination_cidr_block      = "18.0.0.0/24"
  vpc_peering_connection_id   = aws_vpc_peering_connection.this.id
}

resource "aws_route" "peering_vpc_to_target" {
  route_table_id            = module.network[1].private_route_table_id[0]
  destination_cidr_block    = "10.0.0.0/24"
  vpc_peering_connection_id = aws_vpc_peering_connection.this.id
}

resource "aws_route" "peering_vpc_to_target_b" {
  route_table_id            = module.network[1].private_route_table_id[1]
  destination_cidr_block    = "10.0.0.0/24"
  vpc_peering_connection_id = aws_vpc_peering_connection.this.id
}