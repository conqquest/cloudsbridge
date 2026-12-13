locals {
  name_prefix = "${lower(var.project_name)}-${lower(var.environment)}"

  common_tags = merge(
    {
      Project     = var.project_name
      Environment = var.environment
      ManagedBy   = "Terraform"
    },
    var.tags
  )
}

resource "aws_vpc" "this" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = merge(local.common_tags, {
    Name = "${local.name_prefix}-vpc"
  })
}

# Lock down the VPC default security group so no implicit rules remain open.
resource "aws_default_security_group" "default" {
  vpc_id = aws_vpc.this.id

  tags = merge(local.common_tags, {
    Name = "${local.name_prefix}-default-sg-restricted"
  })
}

resource "aws_subnet" "public" {
  vpc_id                  = aws_vpc.this.id
  cidr_block              = var.public_subnet_cidr
  availability_zone       = var.availability_zone
  map_public_ip_on_launch = var.map_public_ip_on_launch

  tags = merge(local.common_tags, {
    Name = "${local.name_prefix}-public-subnet"
    Tier = "public"
  })
}

resource "aws_subnet" "private" {
  vpc_id                  = aws_vpc.this.id
  cidr_block              = var.private_subnet_cidr
  availability_zone       = var.availability_zone
  map_public_ip_on_launch = false

  tags = merge(local.common_tags, {
    Name = "${local.name_prefix}-private-subnet"
    Tier = "private"
  })
}

resource "aws_internet_gateway" "this" {
  vpc_id = aws_vpc.this.id

  tags = merge(local.common_tags, {
    Name = "${local.name_prefix}-igw"
  })
}

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.this.id

  tags = merge(local.common_tags, {
    Name = "${local.name_prefix}-public-rt"
    Tier = "public"
  })
}

resource "aws_route" "public_internet" {
  route_table_id         = aws_route_table.public.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.this.id
}

resource "aws_route_table_association" "public" {
  subnet_id      = aws_subnet.public.id
  route_table_id = aws_route_table.public.id
}

resource "aws_route_table" "private" {
  vpc_id = aws_vpc.this.id

  tags = merge(local.common_tags, {
    Name = "${local.name_prefix}-private-rt"
    Tier = "private"
  })
}

resource "aws_route_table_association" "private" {
  subnet_id      = aws_subnet.private.id
  route_table_id = aws_route_table.private.id
}

resource "aws_security_group" "public_app" {
  name_prefix            = "${local.name_prefix}-public-app-sg-"
  description            = "Security group for public-tier application/load-balancer resources"
  vpc_id                 = aws_vpc.this.id
  revoke_rules_on_delete = true

  lifecycle {
    create_before_destroy = true
  }

  tags = merge(local.common_tags, {
    Name = "${local.name_prefix}-public-app-sg"
    Tier = "public"
  })
}

resource "aws_vpc_security_group_ingress_rule" "public_custom" {
  for_each = var.public_ingress_rules

  security_group_id = aws_security_group.public_app.id
  description       = each.value.description
  from_port         = each.value.from_port
  to_port           = each.value.to_port
  ip_protocol       = each.value.ip_protocol
  cidr_ipv4         = each.value.cidr_ipv4

  tags = merge(local.common_tags, {
    Name = "${local.name_prefix}-public-ingress-${each.key}"
  })
}

resource "aws_vpc_security_group_egress_rule" "public_to_private_app" {
  security_group_id            = aws_security_group.public_app.id
  description                  = "Allow outbound application traffic to the private tier security group"
  from_port                    = var.app_port
  to_port                      = var.app_port
  ip_protocol                  = "tcp"
  referenced_security_group_id = aws_security_group.private.id

  tags = merge(local.common_tags, {
    Name = "${local.name_prefix}-public-to-private-app"
  })
}

resource "aws_vpc_security_group_egress_rule" "public_custom" {
  for_each = var.public_egress_rules

  security_group_id = aws_security_group.public_app.id
  description       = each.value.description
  from_port         = each.value.from_port
  to_port           = each.value.to_port
  ip_protocol       = each.value.ip_protocol
  cidr_ipv4         = each.value.cidr_ipv4

  tags = merge(local.common_tags, {
    Name = "${local.name_prefix}-public-egress-${each.key}"
  })
}

resource "aws_security_group" "private" {
  name_prefix            = "${local.name_prefix}-private-sg-"
  description            = "Security group for private-tier workloads (isolated from public internet)"
  vpc_id                 = aws_vpc.this.id
  revoke_rules_on_delete = true

  lifecycle {
    create_before_destroy = true
  }

  tags = merge(local.common_tags, {
    Name = "${local.name_prefix}-private-sg"
    Tier = "private"
  })
}

resource "aws_vpc_security_group_ingress_rule" "private_from_public_app" {
  security_group_id            = aws_security_group.private.id
  description                  = "Allow inbound application traffic only from the public tier security group"
  from_port                    = var.app_port
  to_port                      = var.app_port
  ip_protocol                  = "tcp"
  referenced_security_group_id = aws_security_group.public_app.id

  tags = merge(local.common_tags, {
    Name = "${local.name_prefix}-private-from-public-app"
  })
}

resource "aws_vpc_security_group_ingress_rule" "private_custom" {
  for_each = var.private_ingress_rules

  security_group_id = aws_security_group.private.id
  description       = each.value.description
  from_port         = each.value.from_port
  to_port           = each.value.to_port
  ip_protocol       = each.value.ip_protocol
  cidr_ipv4         = each.value.cidr_ipv4

  tags = merge(local.common_tags, {
    Name = "${local.name_prefix}-private-ingress-${each.key}"
  })
}

resource "aws_vpc_security_group_egress_rule" "private_vpc_internal" {
  security_group_id = aws_security_group.private.id
  description       = "Allow internal VPC communication from private tier"
  from_port         = 443
  to_port           = 443
  ip_protocol       = "tcp"
  cidr_ipv4         = var.vpc_cidr

  tags = merge(local.common_tags, {
    Name = "${local.name_prefix}-private-vpc-egress"
  })
}

resource "aws_vpc_security_group_egress_rule" "private_custom" {
  for_each = var.private_egress_rules

  security_group_id = aws_security_group.private.id
  description       = each.value.description
  from_port         = each.value.from_port
  to_port           = each.value.to_port
  ip_protocol       = each.value.ip_protocol
  cidr_ipv4         = each.value.cidr_ipv4

  tags = merge(local.common_tags, {
    Name = "${local.name_prefix}-private-egress-${each.key}"
  })
}
