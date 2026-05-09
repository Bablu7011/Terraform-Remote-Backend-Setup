provider "aws" {
	region = "ap-south-1"
}

resource "aws_instance" "my_ec2_instacne" {
	count = 2
	ami = "ami-034a8236c75419857"
	instance_type = "t2.micro"
	tags =  {
	name = "my-instance-01"
}
}
