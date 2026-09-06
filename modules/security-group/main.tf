resource "aws_security_group" "eks_nodes" {
  name        = "eks-nodes-sg"
  description = "EKS Worker Nodes"
  vpc_id      = var.vpc_id
  tags = {
    Name = "eks-nodes-sg"
  }
}

resource "aws_vpc_security_group_egress_rule" "eks_egress" {
  security_group_id = aws_security_group.eks_nodes.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}

resource "aws_security_group" "rds" {
  name        = "rds-sg"
  description = "RDS"
  vpc_id      = var.vpc_id
  tags = {
    Name = "rds-sg"
  }

}

resource "aws_vpc_security_group_ingress_rule" "eks_to_rds" {
  security_group_id            = aws_security_group.rds.id
  referenced_security_group_id = aws_security_group.eks_nodes.id
  from_port                    = 5432
  to_port                      = 5432
  ip_protocol                  = "tcp"
}

resource "aws_security_group" "redis" {
  name        = "redis-sg"
  description = "Redis"
  vpc_id      = var.vpc_id
  tags = {
    Name = "redis-sg"
  }
}

resource "aws_vpc_security_group_ingress_rule" "eks_to_redis" {

  security_group_id            = aws_security_group.redis.id
  referenced_security_group_id = aws_security_group.eks_nodes.id

  from_port = 6379
  to_port   = 6379

  ip_protocol = "tcp"
}

resource "aws_security_group" "efs" {
  name        = "efs-sg"
  description = "EFS"
  vpc_id      = var.vpc_id
  tags = {
    Name = "efs-sg"
  }
}

resource "aws_vpc_security_group_ingress_rule" "eks_to_efs" {
  security_group_id            = aws_security_group.efs.id
  referenced_security_group_id = aws_security_group.eks_nodes.id
  from_port                    = 2049
  to_port                      = 2049
  ip_protocol                  = "tcp"
}
