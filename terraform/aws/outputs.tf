output "vpc_id" {
  description = "The ID of the VPC"
  value       = aws_vpc.hybrid_cloud_vpc.id
}
