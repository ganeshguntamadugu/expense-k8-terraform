module "bastion_ec2_instance" {
    source = "terraform-aws-modules/ec2-instance/aws"
    ami = data.aws_ami.expense.id
    name = "${local.instance_name}-bastion"

    instance_type = "t3.micro"

    create_security_group = false
    
    vpc_security_group_ids = [local.bastion_sg_id]
    subnet_id     = local.public_subnet_id

    # user_data = file("bastion.sh")

    tags = merge(
        var.common_tags,
        var.bastion_tags,
        {
            Name = "${local.instance_name}-bastion"
        }
    )
}


resource "null_resource" "bastion" {
  # Changes to any instance of the cluster requires re-provisioning
  triggers = {
    instance_id = module.bastion_ec2_instance.id 
  }

  # Bootstrap script can run on any instance of the cluster
  # So we just choose the first in this case
  connection {
        type     = "ssh"
        user     = "ec2-user"
        password = "DevOps321"
        host     = module.bastion_ec2_instance.public_ip
  }

   provisioner "file" {
    source      = "bastion.sh"
    destination = "/tmp/bastion.sh"
  }

  provisioner "remote-exec" {
    # Bootstrap script called with private_ip of each node in the cluster
    inline = [
      "chmod +x /tmp/bastion.sh",
      "sudo sh /tmp/bastion.sh"
    ]
  }
}