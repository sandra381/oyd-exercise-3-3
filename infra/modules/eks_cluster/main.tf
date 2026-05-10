module "eks" {
    source  = "terraform-aws-modules/eks/aws"
    version = "~> 20.0"

    cluster_name    = var.cluster_name
    cluster_version = var.cluster_version

    vpc_id     = var.vpc_id
    subnet_ids = var.subnet_ids

    # Sin esto, el usuario que corrió apply no puede usar kubectl (error 403)
    enable_cluster_creator_admin_permissions = true

    # Sin esto, EKS cobra soporte extendido al vencer la ventana estándar
    cluster_upgrade_policy = {
        support_type = "STANDARD"
    }

    cluster_endpoint_public_access = true

    eks_managed_node_groups = {
        default = {
        instance_types = [var.node_instance_type]

        # Sin esto, los nodos t4g usan AMI x86 y fallan al arrancar (exec format error)
        ami_type = "AL2023_ARM_64_STANDARD"

        min_size     = var.node_min_size
        max_size     = var.node_max_size
        desired_size = var.node_desired_size
        }
    }
}