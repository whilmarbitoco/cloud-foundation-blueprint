locals {
  name_prefix = "${var.environment}-${var.vpc_mode}"

  tgw_id = var.create_transit_gateway ? aws_ec2_transit_gateway.this[0].id : var.transit_gateway_id
}

# VPC
resource "aws_vpc" "this" {
  cidr_block           = var.vpc_cidr
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = merge(var.tags, {
    Name        = "${var.environment}-${var.vpc_mode}"
    Environment = var.environment
    Layer       = "networking"
  })
}

# Internet Gateway — hub only
resource "aws_internet_gateway" "this" {
  count  = var.vpc_mode == "hub" ? 1 : 0
  vpc_id = aws_vpc.this.id

  tags = merge(var.tags, {
    Name        = "${var.environment}-igw"
    Environment = var.environment
  })
}

# Elastic IPs for NAT Gateways — hub only
resource "aws_eip" "nat" {
  count  = var.vpc_mode == "hub" ? length(var.nat_subnet_cidrs) : 0
  domain = "vpc"

  tags = merge(var.tags, {
    Name        = "${local.name_prefix}-nat-eip-${count.index}"
    Environment = var.environment
  })
}

# NAT Gateways — hub only, one per AZ
resource "aws_nat_gateway" "this" {
  count = var.vpc_mode == "hub" ? length(var.nat_subnet_cidrs) : 0

  allocation_id = aws_eip.nat[count.index].id
  subnet_id     = aws_subnet.nat[count.index].id

  tags = merge(var.tags, {
    Name        = "${local.name_prefix}-nat-${count.index}"
    Environment = var.environment
  })
}

# NAT subnets — hub only
resource "aws_subnet" "nat" {
  count = var.vpc_mode == "hub" ? length(var.nat_subnet_cidrs) : 0

  vpc_id                  = aws_vpc.this.id
  cidr_block              = var.nat_subnet_cidrs[count.index]
  availability_zone       = var.availability_zones[count.index]
  map_public_ip_on_launch = false

  tags = merge(var.tags, {
    Name        = "${var.environment}-nat-${count.index}"
    Environment = var.environment
    Tier        = "nat"
  })
}

# Private workload subnets
resource "aws_subnet" "private" {
  count = length(var.private_subnet_cidrs)

  vpc_id            = aws_vpc.this.id
  cidr_block        = var.private_subnet_cidrs[count.index]
  availability_zone = var.availability_zones[count.index]

  tags = merge(var.tags, {
    Name        = "${var.environment}-private-${count.index}"
    Environment = var.environment
    Tier        = "private"
  })
}

# Inspection subnets — hub only
resource "aws_subnet" "inspection" {
  count = var.vpc_mode == "hub" ? length(var.inspection_subnet_cidrs) : 0

  vpc_id            = aws_vpc.this.id
  cidr_block        = var.inspection_subnet_cidrs[count.index]
  availability_zone = var.availability_zones[count.index]

  tags = merge(var.tags, {
    Name        = "${var.environment}-inspection-${count.index}"
    Environment = var.environment
    Tier        = "inspection"
  })
}

# NAT route table — hub only
resource "aws_route_table" "nat" {
  count  = var.vpc_mode == "hub" ? 1 : 0
  vpc_id = aws_vpc.this.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.this[0].id
  }

  tags = merge(var.tags, {
    Name        = "${var.environment}-nat-rt"
    Environment = var.environment
  })
}

resource "aws_route_table_association" "nat" {
  count = var.vpc_mode == "hub" ? length(var.nat_subnet_cidrs) : 0

  subnet_id      = aws_subnet.nat[count.index].id
  route_table_id = aws_route_table.nat[0].id
}

# Private route tables
resource "aws_route_table" "private" {
  count  = length(var.private_subnet_cidrs)
  vpc_id = aws_vpc.this.id

  dynamic "route" {
    for_each = var.vpc_mode == "hub" && length(var.nat_subnet_cidrs) > 0 ? [1] : []
    content {
      cidr_block     = "0.0.0.0/0"
      nat_gateway_id = aws_nat_gateway.this[count.index].id
    }
  }

  tags = merge(var.tags, {
    Name        = "${var.environment}-private-rt-${count.index}"
    Environment = var.environment
  })
}

resource "aws_route_table_association" "private" {
  count = length(var.private_subnet_cidrs)

  subnet_id      = aws_subnet.private[count.index].id
  route_table_id = aws_route_table.private[count.index].id
}

# Transit Gateway — created only by hub
resource "aws_ec2_transit_gateway" "this" {
  count = var.create_transit_gateway ? 1 : 0

  amazon_side_asn                 = var.tgw_asn
  auto_accept_shared_attachments  = var.tgw_auto_accept
  default_route_table_association = var.tgw_default_route_table_association
  default_route_table_propagation = var.tgw_default_route_table_propagation
  dns_support                     = "enable"
  vpn_ecmp_support                = "enable"

  tags = merge(var.tags, {
    Name        = "${var.environment}-tgw"
    Environment = var.environment
  })
}

# TGW route table — created only by hub
resource "aws_ec2_transit_gateway_route_table" "this" {
  count = var.create_transit_gateway ? 1 : 0

  transit_gateway_id = aws_ec2_transit_gateway.this[0].id

  tags = merge(var.tags, {
    Name        = "${var.environment}-tgw-rt"
    Environment = var.environment
  })
}

# TGW attachment — attaches this VPC to a TGW (hub or spoke)
resource "aws_ec2_transit_gateway_vpc_attachment" "this" {
  count = local.tgw_id != null ? 1 : 0

  transit_gateway_id = local.tgw_id
  vpc_id             = aws_vpc.this.id
  subnet_ids         = aws_subnet.private[*].id

  transit_gateway_default_route_table_association = var.tgw_default_route_table_association
  transit_gateway_default_route_table_propagation = var.tgw_default_route_table_propagation

  tags = merge(var.tags, {
    Name        = "${var.environment}-tgw-attach"
    Environment = var.environment
  })
}

# Spoke VPC private routes point to TGW for all traffic (egress via hub)
resource "aws_route" "spoke_tgw_default" {
  count = var.vpc_mode == "spoke" && local.tgw_id != null ? length(aws_route_table.private) : 0

  route_table_id         = aws_route_table.private[count.index].id
  destination_cidr_block = "0.0.0.0/0"
  transit_gateway_id     = local.tgw_id
}

# VPC Flow Logs
resource "aws_cloudwatch_log_group" "flow_logs" {
  count = var.enable_flow_logs ? 1 : 0

  name              = "/aws/vpc-flow-logs/${var.environment}-${var.vpc_mode}"
  retention_in_days = var.flow_logs_retention_days

  tags = merge(var.tags, {
    Environment = var.environment
  })
}

resource "aws_flow_log" "this" {
  count = var.enable_flow_logs ? 1 : 0

  iam_role_arn    = aws_iam_role.flow_logs[0].arn
  log_destination = aws_cloudwatch_log_group.flow_logs[0].arn
  traffic_type    = "ALL"
  vpc_id          = aws_vpc.this.id

  tags = merge(var.tags, {
    Name        = "${var.environment}-flow-logs"
    Environment = var.environment
  })
}

resource "aws_iam_role" "flow_logs" {
  count = var.enable_flow_logs ? 1 : 0

  name = "${local.name_prefix}-flow-logs-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "vpc-flow-logs.amazonaws.com"
        }
      }
    ]
  })

  tags = merge(var.tags, {
    Environment = var.environment
  })
}

resource "aws_iam_role_policy" "flow_logs" {
  count = var.enable_flow_logs ? 1 : 0

  name = "${local.name_prefix}-flow-logs-policy"
  role = aws_iam_role.flow_logs[0].id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "logs:CreateLogStream",
          "logs:PutLogEvents",
          "logs:DescribeLogGroups",
          "logs:DescribeLogStreams"
        ]
        Resource = "*"
      }
    ]
  })
}

# Centralized inspection route — hub only
resource "aws_route" "inspection" {
  count = var.vpc_mode == "hub" && var.enable_centralized_inspection ? length(aws_route_table.private) : 0

  route_table_id         = aws_route_table.private[count.index].id
  destination_cidr_block = "0.0.0.0/0"
  network_interface_id   = var.inspection_eni_id
}
