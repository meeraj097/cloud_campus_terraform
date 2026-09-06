resource "aws_eks_cluster" "this" {
  name     = "${var.environment}-eks-cluster"
  role_arn = var.cluster_role_arn
  version  = "1.34"

  vpc_config {
    subnet_ids              = var.private_subnet_ids

    endpoint_private_access = true
    endpoint_public_access  = true
  }

  enabled_cluster_log_types = [
    "api",
    "audit",
    "authenticator",
    "controllerManager",
    "scheduler"
  ]
}


# Node → EKS API
resource "aws_vpc_security_group_ingress_rule" "cluster_from_nodes" {
  security_group_id            = aws_eks_cluster.this.vpc_config[0].cluster_security_group_id
  referenced_security_group_id = var.eks_nodes_sg_id

  from_port = 443
  to_port   = 443

  ip_protocol = "tcp"
}


# EKS control plane → Node
#
# LAB / LEARNING ENVIRONMENT:
# Allow all traffic from the EKS cluster security group
# to the node security group.
#
# This includes the AWS Load Balancer Controller webhook
# traffic on TCP/9443.
resource "aws_vpc_security_group_ingress_rule" "nodes_from_cluster" {
  security_group_id            = var.eks_nodes_sg_id
  referenced_security_group_id = aws_eks_cluster.this.vpc_config[0].cluster_security_group_id

  ip_protocol = "-1"
}


# Node → Node
#
# Allow unrestricted communication between nodes.
resource "aws_vpc_security_group_ingress_rule" "nodes_from_nodes" {
  security_group_id            = var.eks_nodes_sg_id
  referenced_security_group_id = var.eks_nodes_sg_id

  ip_protocol = "-1"
}


resource "aws_launch_template" "system" {
  name = "${var.environment}-system-ng"

  vpc_security_group_ids = [
    var.eks_nodes_sg_id
  ]
}


resource "aws_eks_node_group" "system" {
  cluster_name    = aws_eks_cluster.this.name
  node_group_name = "${var.environment}-system-ng"
  node_role_arn   = var.node_role_arn

  subnet_ids = var.private_subnet_ids

  capacity_type  = "ON_DEMAND"
  ami_type       = "AL2023_x86_64_STANDARD"
  instance_types = ["m7i-flex.large"]

  launch_template {
    id      = aws_launch_template.system.id
    version = aws_launch_template.system.latest_version
  }

  scaling_config {
    desired_size = 2
    min_size     = 2
    max_size     = 5
  }

  update_config {
    max_unavailable = 1
  }

  depends_on = [
    aws_eks_cluster.this,
    aws_vpc_security_group_ingress_rule.cluster_from_nodes,
    aws_vpc_security_group_ingress_rule.nodes_from_cluster,
    aws_vpc_security_group_ingress_rule.nodes_from_nodes
  ]
}

