package example;

import com.amazonaws.services.lambda.runtime.Context;
import com.amazonaws.services.lambda.runtime.RequestHandler;
import com.amazonaws.services.lambda.runtime.events.APIGatewayV2HTTPEvent;
import com.amazonaws.services.lambda.runtime.events.APIGatewayV2HTTPResponse;

import java.time.Instant;
import java.util.HashMap;
import java.util.Map;

public class Handler implements RequestHandler<APIGatewayV2HTTPEvent, APIGatewayV2HTTPResponse> {
    @Override
    public APIGatewayV2HTTPResponse handleRequest(APIGatewayV2HTTPEvent event, Context context) {
        String name = "World";
        if (event != null && event.getQueryStringParameters() != null) {
            String param = event.getQueryStringParameters().get("name");
            if (param != null && !param.isEmpty()) {
                name = param;
            }
        }

        String body = String.format(
                "{\"message\":\"Hello, %s!\",\"requestId\":\"%s\",\"timestamp\":\"%s\"}",
                name,
                context.getAwsRequestId(),
                Instant.now().toString()
        );

        Map<String, String> headers = new HashMap<>();
        headers.put("Content-Type", "application/json");

        APIGatewayV2HTTPResponse response = new APIGatewayV2HTTPResponse();
        response.setStatusCode(200);
        response.setHeaders(headers);
        response.setBody(body);
        return response;
    }
}