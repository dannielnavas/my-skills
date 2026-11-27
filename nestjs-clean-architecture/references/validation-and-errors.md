# Validation, DTOs, and RFC 9457 Error Handling

## Global Bootstrap (`main.ts`)

Always configure strict validation, graceful shutdown, and versioning in `main.ts`:

```ts
app.enableShutdownHooks();
app.enableVersioning({ type: VersioningType.URI, defaultVersion: '1' });
app.setGlobalPrefix('api');

app.useGlobalPipes(
  new ValidationPipe({
    whitelist: true,
    forbidNonWhitelisted: true,
    transform: true,
    transformOptions: { enableImplicitConversion: false },
  }),
);
```

- `whitelist: true` strips unknown properties.
- `forbidNonWhitelisted: true` rejects requests with unexpected fields (`400 Bad Request`), preventing mass-assignment bugs.
- `transform: true` instantiates DTO classes so decorators and types work reliably.

---

## RFC 9457 Problem Details Filter

Every error response should share a single predictable JSON shape that Angular can handle uniformly:

```json
{
  "type": "https://api.example.com/errors/order-already-shipped",
  "title": "Conflict",
  "status": 409,
  "detail": "Order ord_123 cannot be cancelled because it has already shipped.",
  "instance": "/api/v1/orders/ord_123/cancel",
  "requestId": "req_9f8e7d6c"
}
```

### Filter Rules
- Map known `HttpException` subclasses to their HTTP status and safe message.
- Map validation errors into an `errors` array (`[{ field, message }]`) without exposing class internals.
- Catch unknown/unhandled errors, log full stack trace with `requestId` on the server, and return a generic `500 Internal Server Error` payload to the client.

---

## Typed Configuration (Zero `process.env` Scatter)

Validate environment variables once at bootstrap using Zod (or Joi) inside `ConfigModule.forRoot({ validate })`. If a required secret or DB URL is missing, fail fast at startup rather than crashing on the first HTTP request.
