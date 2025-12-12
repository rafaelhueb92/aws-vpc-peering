variable "auth" {
    type = object({
        region = string
        assume_role_arn = string
    })

    default = {
        assume_role_arn = "arn:aws:iam::180294221572:role/WorkshopNaNuvemRole"
        region = "us-east-1"
    }
}

variable "tags" { 
    type = map(string)
    default = {
        Project = "peering-proof"
        Environment = "Production"
    }
}

variable "vpc" { 
    type = object({
        cidr = string
        name = string
        internet_gateway_name = string
        nat_gateway_name = string
        public_route_table_name = string
        private_route_table_name = string
        eip_name = string
        ec2_name_tag = string
        public_subnets = list(object({
            name = string
            cidr_block = string
            availability_zone = string
            map_public_ip_on_launch = bool
        }))
        private_subnets = list(object({
            name = string
            cidr_block = string
            availability_zone = string
            map_public_ip_on_launch = bool
        }))
    })
    default = {
        cidr                     = "10.0.0.0/24"
        name                     = "peering-a-vpc"
        internet_gateway_name    = "peering-a-igw"
        nat_gateway_name         = "nat-gateway"
        public_route_table_name  = "public-route-table"
        private_route_table_name = "private-route-table"
        eip_name                 = "nat-gateway-eip"
        ec2_name_tag             = "ec2-peering-a"
        public_subnets = [{
            name = "peering-a-public-subnet-us-east-1a"
            cidr_block = "10.0.0.0/27"
            availability_zone = "us-east-1a"
            map_public_ip_on_launch = true
        },{
            name = "peering-a-public-subnet-us-east-1b"
            cidr_block = "10.0.0.64/27"
            availability_zone = "us-east-1b"
            map_public_ip_on_launch = true
        }]
        private_subnets = [{
            name = "peering-a-private-subnet-us-east-1a"
            cidr_block = "10.0.0.32/27"
            availability_zone = "us-east-1a"
            map_public_ip_on_launch = false
        },{
            name = "peering-a-private-subnet-us-east-1b"
            cidr_block = "10.0.0.96/27"
            availability_zone = "us-east-1b"
            map_public_ip_on_launch = false
        }]
    }
}