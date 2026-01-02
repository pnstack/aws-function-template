import json
import datetime


def handler(event, context):
    name = "World"
    if event and isinstance(event, dict):
        params = event.get("queryStringParameters") or {}
        name = params.get("name") or "World"

    return {
        "statusCode": 200,
        "headers": {"Content-Type": "application/json"},
        "body": json.dumps(
            {
                "message": f"Hello, {name}!",
                "requestId": context.aws_request_id,
                "timestamp": datetime.datetime.utcnow().isoformat() + "Z",
            }
        ),
    }