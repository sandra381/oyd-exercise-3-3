output "cluster_name" {
    description = "Name of the EKS cluster"
    value       = module.eks_cluster.cluster_name
}
output "cluster_endpoint" {
    description = "API server endpoint of the EKS cluster"
    value       = module.eks_cluster.cluster_endpoint
}
output "cluster_certificate_authority_data" {
    description = "Base64-encoded certificate authority data for the cluster"
    value       = module.eks_cluster.cluster_certificate_authority_data
    sensitive   = true
}
