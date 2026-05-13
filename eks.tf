module "eks" {
  
  #This is to import module template from terraform registry for EKS cluster creation
  source = "terraform-aws-modules/eks/aws"
  version = "~> 20.0"

    #this is for cluster configuration
  cluster_name    = local.vpc_name
  cluster_version = "1.31"
  cluster_endpoint_public_access = true

  #This is for control plane and worker node configuration
  control_plane_subnet_ids = module.vpc.intra_subnets
  vpc_id     = module.vpc.vpc_id
  subnet_ids = module.vpc.private_subnets

  cluster_addons = {
    vpc-cni = {
      most_recent = true
    }
    kube-proxy = {
      most_recent = true
    }
   coredns = {
      most_recent                 = true
      resolve_conflicts_on_create = "OVERWRITE"
      configuration_values = jsonencode({
        replicaCount = 1          # ← minimum for small clusters
      })
    }
    aws-ebs-csi-driver = {
      most_recent = true
    }

  } 
  #This is to manage worker nodes using EKS managed node group
  eks_managed_node_groups = {
    ani_cluster_ng = {
      # Starting on 1.30, AL2023 is the default AMI type for EKS managed node groups
      instance_types = ["t3.micro"]
      attach_cluster_security_group = true

      min_size     = 2
      max_size     = 3
      desired_size = 2

      capacity_type = "ON_DEMAND"
    }
  }


  tags = {
    Environment = local.env
    Terraform  = "true"
    }
  }

