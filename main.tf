provider "aws" {
  region = "us-east-1"
}

resource "aws_iam_role" "redshift_role" {
  name = "AmazonRedshift-CommandsAccessRole-my-stack" # ajusta al nombre creado por CFN
  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [{
      Effect = "Allow",
      Principal = { Service = "redshift.amazonaws.com" }
      Action = "sts:AssumeRole"
    }]
  })
  # note: managed_policy_arns is not strictly required for import, can add for future plan/apply
}

resource "aws_iam_role_policy_attachment" "redshift_attach" {
  role       = aws_iam_role.redshift_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonRedshiftAllCommandsFullAccess"
}

resource "aws_redshift_cluster" "redshift" {
  cluster_identifier = "redshift-cluster"    # debe coincidir con el CFN
  database_name      = "dev"
  master_username    = "awsuser"
  master_password    = "CHANGE_ME"           # no uses plaintext en producción; para importar, el password no importa
  node_type          = "ra3.4xlarge"
  number_of_nodes    = 2
  iam_roles          = [aws_iam_role.redshift_role.arn]
  skip_final_snapshot = true
}

