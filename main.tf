resource "aws_vpc" "my-vpc" {
  cidr_block = var.Network_values.cidr_vpc
  tags = {
    Name = var.Network_values.Name_vpc
  }
}
resource "aws_subnet" "subnets" {
    count = local.subnet-values
    vpc_id            = aws_vpc.my-vpc.id
    cidr_block        = var.Network_values.subnets.cidr_sub[count.index]
    availability_zone = var.Network_values.subnets.az[count.index]
    tags = {
        Name = var.Network_values.subnets.Name_sub[count.index]
  }
   depends_on = [aws_vpc.my-vpc] 
  
  } 
  
resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.my-vpc.id
  tags = {
    Name = "my-vpc igw"
  }
   depends_on = [aws_vpc.my-vpc] 
}

resource "aws_route_table" "table" {
  vpc_id = aws_vpc.my-vpc.id

  route {
  cidr_block = "0.0.0.0/0"
  gateway_id = aws_internet_gateway.igw.id
}
tags = {
 Name ="route_table" 
}
depends_on = [aws_vpc.my-vpc,aws_subnet.subnets,aws_internet_gateway.igw]
}
resource "aws_route_table_association" "route_table" {
  count =local.subnet-values
  route_table_id =aws_route_table.table.id
  subnet_id = aws_subnet.subnets[count.index].id
  depends_on = [ aws_route_table.table,aws_subnet.subnets ]
}
resource "aws_security_group" "sg" {
  name   = "my-sg"
  vpc_id = aws_vpc.my-vpc.id

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
}
resource "aws_instance" "myinstance" {
   count =local.subnet-values
   ami = "ami-08d59269edddde222"
   instance_type = "t3.micro"
   key_name = "nandini"
   subnet_id = aws_subnet.subnets[count.index].id
   vpc_security_group_ids = [aws_security_group.sg.id]
   tags = {
     Name ="sravanthi,nandini"
   }
   depends_on =[aws_vpc.my-vpc,aws_subnet.subnets,aws_internet_gateway.igw,aws_route_table_association.route_table ]
   }
