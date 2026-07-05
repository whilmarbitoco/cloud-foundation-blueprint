output "vpc_id" {
  description = "VPC ID"
  value       = aws_vpc.this.id
}

output "vpc_cidr" {
  description = "VPC CIDR block"
  value       = aws_vpc.this.cidr_block
}

output "private_subnet_ids" {
  description = "List of private subnet IDs"
  value       = aws_subnet.private[*].id
}

output "private_subnet_cidrs" {
  description = "List of private subnet CIDRs"
  value       = aws_subnet.private[*].cidr_block
}

output "nat_subnet_ids" {
  description = "List of NAT subnet IDs"
  value       = var.vpc_mode == "hub" ? aws_subnet.nat[*].id : []
}

output "transit_gateway_id" {
  description = "Transit Gateway ID (set when create_transit_gateway is true)"
  value       = var.create_transit_gateway ? aws_ec2_transit_gateway.this[0].id : null
}

output "transit_gateway_route_table_id" {
  description = "Transit Gateway route table ID"
  value       = var.create_transit_gateway ? aws_ec2_transit_gateway_route_table.this[0].id : null
}

output "transit_gateway_attachment_id" {
  description = "Transit Gateway VPC attachment ID"
  value       = local.tgw_id != null ? aws_ec2_transit_gateway_vpc_attachment.this[0].id : null
}

output "nat_gateway_eips" {
  description = "Elastic IPs for NAT gateways"
  value       = var.vpc_mode == "hub" ? aws_eip.nat[*].public_ip : []
}

output "flow_log_group" {
  description = "CloudWatch log group for VPC flow logs"
  value       = var.enable_flow_logs ? aws_cloudwatch_log_group.flow_logs[0].name : null
}
