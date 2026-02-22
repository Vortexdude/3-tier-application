# -------------------
# Database Security Group
# -------------------
resource "aws_security_group" "database" {
  name        = "${var.client_name}-database-sg"
  description = "Security group for database instances"
  vpc_id      = var.vpc_id

  # PostgreSQL access from application tier
  ingress {
    description = "PostgreSQL from app tier"
    from_port   = 5432
    to_port     = 5432
    protocol    = "tcp"
    security_groups = var.app_security_group_ids
  }

  # SSH access from bastion
  ingress {
    description = "SSH from bastion"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    security_groups = var.bastion_security_group_ids
  }

  egress {
    description = "Allow all outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.client_name}-database-sg"
    Role = "database"
  }
}

# -------------------
# Database EC2 Instances
# -------------------
resource "aws_instance" "database" {
  count                     = var.db_instance_count
  ami                       = var.db_ami_id
  instance_type             = var.db_instance_type
  key_name                  = var.key_name
  subnet_id                 = var.private_db_subnet_ids[count.index % length(var.private_db_subnet_ids)]
  vpc_security_group_ids    = [aws_security_group.database.id]

  root_block_device {
    volume_size = var.db_root_volume_size
    volume_type = "gp3"
    encrypted   = true
  }

  # Additional EBS volume for database data
  ebs_block_device {
    device_name = "/dev/sdf"
    volume_size = var.db_data_volume_size
    volume_type = "gp3"
    encrypted   = true
  }

  tags = {
    Name        = "${var.client_name}-database-${count.index + 1}"
    Role        = "database"
    Environment = var.environment
  }

  user_data = base64encode(templatefile("${path.module}/../userdata/database-userdata.sh", {
    db_name     = var.db_name
    db_user     = var.db_user
    db_password = var.db_password
  }))
}

# -------------------
# Database Load Balancer (Optional for HA)
# -------------------
resource "aws_lb" "database" {
  count              = var.enable_database_lb ? 1 : 0
  name               = "${var.client_name}-database-lb"
  internal           = true
  load_balancer_type = "network"
  subnets            = var.private_db_subnet_ids

  enable_deletion_protection = false

  tags = {
    Name = "${var.client_name}-database-lb"
    Role = "database"
  }
}

resource "aws_lb_target_group" "database" {
  count    = var.enable_database_lb ? 1 : 0
  name     = "${var.client_name}-database-tg"
  port     = 5432
  protocol = "TCP"
  vpc_id   = var.vpc_id

  health_check {
    enabled             = true
    healthy_threshold   = 3
    interval            = 30
    matcher             = "200"
    path                = "/"
    port                = "traffic-port"
    protocol            = "TCP"
    timeout             = 5
    unhealthy_threshold = 3
  }

  tags = {
    Name = "${var.client_name}-database-tg"
  }
}

resource "aws_lb_target_group_attachment" "database" {
  count            = var.enable_database_lb ? var.db_instance_count : 0
  target_group_arn = aws_lb_target_group.database[0].arn
  target_id        = aws_instance.database[count.index].id
  port             = 5432
}

resource "aws_lb_listener" "database" {
  count             = var.enable_database_lb ? 1 : 0
  load_balancer_arn = aws_lb.database[0].arn
  port              = "5432"
  protocol          = "TCP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.database[0].arn
  }
}
