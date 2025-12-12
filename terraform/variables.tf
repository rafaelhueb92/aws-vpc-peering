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
    type = list(object({
        cidr = string
        name = string
        internet_gateway_name = string
        public_route_table_name = string
        private_route_table_name = string
        nat_gateway_name = string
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
    }))

    default = [{
        cidr                     = "10.0.0.0/24"
        name                     = "peering-vpc"
        internet_gateway_name    = "peering-igw"
        public_route_table_name  = "public-route-table"
        private_route_table_name = "private-route-table"
        eip_name                 = "nat-gateway-eip"
        ec2_name_tag             = "ec2-peering"
        nat_gateway_name         = null
        public_subnets = [{
            name = "peering-public-subnet-us-east-1a"
            cidr_block = "10.0.0.0/27"
            availability_zone = "us-east-1a"
            map_public_ip_on_launch = true
        },{
            name = "peering-public-subnet-us-east-1b"
            cidr_block = "10.0.0.64/27"
            availability_zone = "us-east-1b"
            map_public_ip_on_launch = true
        }]
        private_subnets = []
    },
    {
        cidr                     = "18.0.0.0/24"
        name                     = "peering-target-vpc"
        nat_gateway_name         = "nat-target-gateway"
        public_route_table_name  = "public-route-target-table"
        private_route_table_name = "private-route-target-table"
        eip_name                 = "nat-gateway-target-eip"
        internet_gateway_name    = "peering-target-igw"
        ec2_name_tag             = "ec2-peering-target"
        public_subnets = [{
            name = "peering-target-public-subnet-us-east-1a"
            cidr_block = "18.0.0.0/27"
            availability_zone = "us-east-1a"
            map_public_ip_on_launch = true
        },{
            name = "peering-target-public-subnet-us-east-1b"
            cidr_block = "18.0.0.64/27"
            availability_zone = "us-east-1b"
            map_public_ip_on_launch = true
        }]
        private_subnets = [{
            name = "peering-target-private-subnet-us-east-1a"
            cidr_block = "18.0.0.32/27"
            availability_zone = "us-east-1a"
            map_public_ip_on_launch = false
        },{
            name = "peering-target-private-subnet-us-east-1b"
            cidr_block = "18.0.0.96/27"
            availability_zone = "us-east-1b"
            map_public_ip_on_launch = false
        }]
    }]

}