resource "aws_controltower_landing_zone" "main" {
  version       = "4.0"
  manifest_json = file("${path.module}/../landing-zone.json")

  depends_on = [
    module.AWSControlTowerAdmin,
    module.AWSControlTowerCloudTrailRole,
    module.AWSControlTowerStackSetRole,
    aws_iam_role_policy.controltower_admin,
    aws_iam_role_policy.controltower_stackset,
  ]
}

module "AWSControlTowerAdmin" {
  source = "git::https://github.com/igor-platform-lab/terraform-modules.git//modules/role?ref=cdb47c57732e9a06e388c723f94aefd85fd055d3"

  role_name        = "AWSControlTowerAdmin"
  role_path        = "/service-role/"
  trusted_services = ["controltower.amazonaws.com"]

  managed_policy_arns = [
    "arn:${data.aws_partition.current.partition}:iam::aws:policy/service-role/AWSControlTowerServiceRolePolicy",
  ]
}

resource "aws_iam_role_policy" "controltower_admin" {
  name = "AWSControlTowerAdminPolicy"
  role = module.AWSControlTowerAdmin.role_name

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = "ec2:DescribeAvailabilityZones"
      Resource = "*"
    }]
  })
}

module "AWSControlTowerCloudTrailRole" {
  source = "git::https://github.com/igor-platform-lab/terraform-modules.git//modules/role?ref=cdb47c57732e9a06e388c723f94aefd85fd055d3"

  role_name        = "AWSControlTowerCloudTrailRole"
  role_path        = "/service-role/"
  trusted_services = ["cloudtrail.amazonaws.com"]

  managed_policy_arns = [
    "arn:${data.aws_partition.current.partition}:iam::aws:policy/service-role/AWSControlTowerCloudTrailRolePolicy",
  ]
}

module "AWSControlTowerStackSetRole" {
  source = "git::https://github.com/igor-platform-lab/terraform-modules.git//modules/role?ref=cdb47c57732e9a06e388c723f94aefd85fd055d3"

  role_name        = "AWSControlTowerStackSetRole"
  role_path        = "/service-role/"
  trusted_services = ["cloudformation.amazonaws.com"]
}

resource "aws_iam_role_policy" "controltower_stackset" {
  name = "AWSControlTowerStackSetRolePolicy"
  role = module.AWSControlTowerStackSetRole.role_name

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = "sts:AssumeRole"
      Resource = "arn:${data.aws_partition.current.partition}:iam::*:role/AWSControlTowerExecution"
    }]
  })
}
