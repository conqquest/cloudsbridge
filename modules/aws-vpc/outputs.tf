output "vpc_id" {
  description = "ID of the created VPC."
  value       = aws_vpc.this.id
}

output "vpc_cidr_block" {
  description = "CIDR block of the created VPC."
  value       = aws_vpc.this.cidr_block
}

output "public_subnet_id" {
  description = "ID of the public subnet."
  value       = aws_subnet.public.id
}

output "public_subnet_cidr_block" {
  description = "CIDR block of the public subnet."
  value       = aws_subnet.public.cidr_block
}

output "private_subnet_id" {
  description = "ID of the private subnet."
  value       = aws_subnet.private.id
}

output "private_subnet_cidr_block" {
  description = "CIDR block of the private subnet."
  value       = aws_subnet.private.cidr_block
}

output "availability_zone" {
  description = "Availability zone assigned to the subnets."
  value       = aws_subnet.public.availability_zone
}

output "internet_gateway_id" {
  description = "ID of the Internet Gateway."
  value       = aws_internet_gateway.this.id
}

output "public_route_table_id" {
  description = "ID of the public route table."
  value       = aws_route_table.public.id
}

output "private_route_table_id" {
  description = "ID of the private route table."
  value       = aws_route_table.private.id
}

output "route_table_ids" {
  description = "Map of route table IDs keyed by tier."
  value = {
    public  = aws_route_table.public.id
    private = aws_route_table.private.id
  }
}

output "public_security_group_id" {
  description = "ID of the public-tier application security group."
  value       = aws_security_group.public_app.id
}

output "private_security_group_id" {
  description = "ID of the private-tier security group."
  value       = aws_security_group.private.id
}

output "security_group_ids" {
  description = "Map of security group IDs keyed by tier."
  value = {
    default_restricted = aws_default_security_group.default.id
    public_app         = aws_security_group.public_app.id
    private            = aws_security_group.private.id
  }
}
