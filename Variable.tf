variable "Network_values" {
  description = "vpc and 4subnets"

  type = object({
    Name_vpc = string
    cidr_vpc = string

    subnets = object({
      Name_sub = list(string)
      cidr_sub = list(string)
      az       = list(string)
    })
  })
}