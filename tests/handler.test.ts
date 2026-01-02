
import { handler } from '../src/handler';
import type { Context, APIGatewayProxyEventV2 } from 'aws-lambda';

test('returns greeting with provided name', async () => {
  const event: APIGatewayProxyEventV2 = { 
    version: '2.0',
    routeKey: '',
    rawPath: '/',
    rawQueryString: '',
    headers: {},
    queryStringParameters: { name: 'Nguyen' },
    requestContext: {} as any,
    isBase64Encoded: false,
  };
  const context: Context = { awsRequestId: 'req-123' } as any;

  const res = await handler(event, context);
  expect(res.statusCode).toBe(200);
  const body = JSON.parse(res.body || '{}');
  expect(body.message).toContain('Nguyen');
  expect(body.requestId).toBe('req-123');
});
