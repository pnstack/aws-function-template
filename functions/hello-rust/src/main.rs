use lambda_http::{service_fn, Body, Error, Request, RequestExt, Response};
use serde::Serialize;
use std::collections::HashMap;
use time::format_description::well_known::Rfc3339;
use time::OffsetDateTime;

#[derive(Serialize)]
struct Payload {
    message: String,
    request_id: String,
    timestamp: String,
}

fn get_name(request: &Request) -> String {
    let params: HashMap<String, String> = request
        .query_string_parameters()
        .iter()
        .map(|(k, v)| (k.to_string(), v.to_string()))
        .collect();

    params
        .get("name")
        .filter(|v| !v.is_empty())
        .cloned()
        .unwrap_or_else(|| "World".to_string())
}

async fn handler(request: Request) -> Result<Response<Body>, Error> {
    let name = get_name(&request);
    let request_id = request
        .headers()
        .get("x-amzn-requestid")
        .and_then(|value| value.to_str().ok())
        .unwrap_or_default()
        .to_string();

    let payload = Payload {
        message: format!("Hello, {name}!"),
        request_id,
        timestamp: OffsetDateTime::now_utc()
            .format(&Rfc3339)
            .unwrap_or_default(),
    };

    let body = serde_json::to_string(&payload)?;
    let response = Response::builder()
        .status(200)
        .header("Content-Type", "application/json")
        .body(Body::Text(body))
        .map_err(Box::new)?;

    Ok(response)
}

#[tokio::main]
async fn main() -> Result<(), Error> {
    lambda_http::run(service_fn(handler)).await
}