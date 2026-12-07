resource "aws_eip" "public" {
  domain = "vpc"

  tags = { Name = "hirepath-public" }
}

resource "aws_eip_association" "public" {
  allocation_id        = aws_eip.public.id
  network_interface_id = aws_instance.hirepath.primary_network_interface_id
  allow_reassociation  = false
}

output "public_ipv4" {
  description = "Stable IPv4 address for the public DNS record."
  value       = aws_eip.public.public_ip
  depends_on  = [aws_eip_association.public]
}
