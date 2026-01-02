
resource "aws_lambda_function_url" "public" {
  for_each = var.enable_function_url ? var.functions : {}

  function_name      = aws_lambda_function.this[each.key].arn
  authorization_type = "NONE" # public

  cors {
    allow_credentials = false
    allow_headers     = ["*"]
    allow_methods     = ["GET", "POST"]
    allow_origins     = ["*"]
    max_age           = 86400
  }
}

resource "aws_lambda_permission" "public_url" {
  for_each = var.enable_function_url ? var.functions : {}

  statement_id           = "AllowPublicFunctionUrl-${each.key}"
  action                 = "lambda:InvokeFunctionUrl"
  function_name          = aws_lambda_function.this[each.key].arn
  principal              = "*"
  function_url_auth_type = "NONE"
}

resource "aws_lambda_permission" "public_invoke" {
  for_each = var.enable_function_url ? var.functions : {}

  statement_id  = "AllowPublicInvokeFunction-${each.key}"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.this[each.key].arn
  principal     = "*"
}
