output "sg_ids" {
  value = {
    public_lb   = aws_security_group.public_lb.id
    web         = aws_security_group.web.id
    internal_lb = try(aws_security_group.internal_lb[0].id, null)
    app         = aws_security_group.app.id
    db          = aws_security_group.db.id
  }
}
