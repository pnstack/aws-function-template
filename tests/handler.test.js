"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
const handler_1 = require("../src/handler");
test('returns greeting with provided name', async () => {
    const event = {
        version: '2.0',
        routeKey: '',
        rawPath: '/',
        rawQueryString: '',
        headers: {},
        queryStringParameters: { name: 'Nguyen' },
        requestContext: {},
        isBase64Encoded: false,
    };
    const context = { awsRequestId: 'req-123' };
    const res = await (0, handler_1.handler)(event, context);
    expect(res.statusCode).toBe(200);
    const body = JSON.parse(res.body || '{}');
    expect(body.message).toContain('Nguyen');
    expect(body.requestId).toBe('req-123');
});
//# sourceMappingURL=handler.test.js.map