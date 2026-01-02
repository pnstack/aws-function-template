
locals {
  function_routes = length(var.functions) == 0 ? {} : merge([
    for fn_key, fn in var.functions :
    { for route in fn.routes : "${fn_key}:${route}" => {
      function_key = fn_key
      route_key    = route
    } }
  ]...)
}

resource "aws_apigatewayv2_api" "http" {
  count = var.enable_http_api ? 1 : 0

  name          = "${var.project_name}-http-api"
  protocol_type = "HTTP"

  cors_configuration {
    allow_headers = ["*"]
    allow_methods = ["GET", "POST", "OPTIONS", "PUT", "DELETE"]
    allow_origins = ["*"]
    max_age       = 86400
  }
}

resource "aws_apigatewayv2_integration" "lambda_proxy" {
  for_each = var.enable_http_api ? var.functions : {}

  api_id                 = aws_apigatewayv2_api.http[0].id
  integration_type       = "AWS_PROXY"
  integration_uri        = aws_lambda_function.this[each.key].arn
  payload_format_version = "2.0"
}

resource "aws_apigatewayv2_route" "routes" {
  for_each = var.enable_http_api ? local.function_routes : {}

  api_id    = aws_apigatewayv2_api.http[0].id
  route_key = each.value.route_key
  target    = "integrations/${aws_apigatewayv2_integration.lambda_proxy[each.value.function_key].id}"
}

resource "aws_apigatewayv2_stage" "default" {
  count = var.enable_http_api ? 1 : 0

  api_id      = aws_apigatewayv2_api.http[0].id
  name        = "$default"
  auto_deploy = true
}

resource "aws_lambda_permission" "apigw_invoke" {
  for_each = var.enable_http_api ? var.functions : {}

  statement_id  = "AllowAPIGatewayInvoke-${each.key}"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.this[each.key].function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_apigatewayv2_api.http[0].execution_arn}/*/*"
}
