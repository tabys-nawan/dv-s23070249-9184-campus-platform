data "aws_ami" "ubuntu" {
  most_recent = true
  owners = ["099720109477"]
  filter {
    name = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }
  filter {
    name = "architecture"
    values = ["x86_64"]
  }
}
resource "aws_security_group" "nodes" {
  name = "${local.prefix}-nodes"
  vpc_id = aws_vpc.main.id
  ingress {
    description = "Internal cluster traffic"
    from_port = 0
    to_port = 0
    protocol = "-1"
    self = true
  }
  ingress {
    description = "HTTP ingress"
    from_port = 80
    to_port = 80
    protocol = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  ingress {
    description = "HTTPS ingress"
    from_port = 443
    to_port = 443
    protocol = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  egress {
    from_port = 0
    to_port = 0
    protocol = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}
resource "aws_instance" "server" {
  ami = data.aws_ami.ubuntu.id
  instance_type = "t3.medium"
  subnet_id = aws_subnet.public.id
  vpc_security_group_ids = [aws_security_group.nodes.id]
  iam_instance_profile = "LabInstanceProfile"
  key_name = "vockey"
  associate_public_ip_address = true
  source_dest_check = false
  metadata_options {
    http_tokens = "required"
  }
  root_block_device {
    volume_size = 30
    volume_type = "gp3"
    encrypted = true
  }
  credit_specification {
    cpu_credits = "standard"
  }
  user_data = <<-EOF
    #!/bin/bash
    set -eu
    echo 'net.ipv4.ip_forward=1' > /etc/sysctl.d/99-nat.conf
    sysctl --system
    cat > /usr/local/sbin/project-nat <<'SCRIPT'
    #!/bin/bash
    set -eu
    DEV=$(ip route show default | awk 'NR==1 {print $5}')
    iptables -t nat -C POSTROUTING -s 10.103.2.0/24 -o "$DEV" -j MASQUERADE || iptables -t nat -A POSTROUTING -s 10.103.2.0/24 -o "$DEV" -j MASQUERADE
    iptables -C FORWARD -s 10.103.2.0/24 -j ACCEPT || iptables -I FORWARD -s 10.103.2.0/24 -j ACCEPT
    iptables -C FORWARD -d 10.103.2.0/24 -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT || iptables -I FORWARD -d 10.103.2.0/24 -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT
    SCRIPT
    chmod 755 /usr/local/sbin/project-nat
    cat > /etc/systemd/system/project-nat.service <<'UNIT'
    [Unit]
    After=network-online.target
    Wants=network-online.target
    [Service]
    Type=oneshot
    ExecStart=/usr/local/sbin/project-nat
    RemainAfterExit=yes
    [Install]
    WantedBy=multi-user.target
    UNIT
    systemctl enable --now project-nat
  EOF
  tags = { Name = "${local.prefix}-server" }
}
resource "aws_route" "private_nat" {
  route_table_id = aws_route_table.private.id
  destination_cidr_block = "0.0.0.0/0"
  network_interface_id = aws_instance.server.primary_network_interface_id
}
resource "aws_instance" "worker" {
  ami = data.aws_ami.ubuntu.id
  instance_type = "t3.medium"
  subnet_id = aws_subnet.private.id
  vpc_security_group_ids = [aws_security_group.nodes.id]
  iam_instance_profile = "LabInstanceProfile"
  key_name = "vockey"
  associate_public_ip_address = false
  metadata_options {
    http_tokens = "required"
  }
  root_block_device {
    volume_size = 30
    volume_type = "gp3"
    encrypted = true
  }
  credit_specification {
    cpu_credits = "standard"
  }
  depends_on = [aws_route.private_nat]
  tags = { Name = "${local.prefix}-worker" }
}
output "server_public_ip" {
  value = aws_instance.server.public_ip
}
output "worker_private_ip" {
  value = aws_instance.worker.private_ip
}
