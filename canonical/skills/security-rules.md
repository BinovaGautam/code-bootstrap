---
id: security-rules
version: "1.0"
description: "JWT auth middleware, API key hashing (SHA-256), service-to-service Bearer token auth, credential encryption (AES-256-GCM), rate limiting, OWASP Top 10 rules, SSRF prevention, webhook HMAC verification. Use when implementing auth, validating tokens, handling webhooks, or performing security review."
portable: true
token_estimate: 2500
---

# Security Rules — Auth + OWASP + Secret Handling

---

## Rule 1: Credentials Never in URLs

Never place credentials, session tokens, or API keys in URL paths, query strings, or fragments. URLs leak via:
- HTTP `Referer` header
- Browser history, autocomplete, device sync
- Server access logs, CDN logs, proxy logs

**Use instead:** httpOnly cookies + `Authorization: Bearer` header for service-to-service.

---

## Rule 2: JWT Session Auth (frontend-to-service)

```typescript
// Middleware pattern — adapt to your HTTP framework
async function requireAuth(req, res, next) {
  const session = await authProvider.getSession(req.headers)
  if (!session) return res.status(401).json({
    success: false,
    error: { code: 'UNAUTHORIZED', message: 'Authentication required' }
  })
  req.userId = session.user.id
  next()
}
```

Key rules:
- Validate on every protected route — never trust client-supplied user IDs
- Session cookie: `httpOnly: true`, `secure: true` (in production), `sameSite: 'lax'`
- Never store JWT secret in code — always from environment variable

---

## Rule 3: API Key Handling

```typescript
// NEVER store plaintext API keys — hash on creation
import { createHash, randomBytes } from 'crypto'

export const hashApiKey = (key: string) =>
  createHash('sha256').update(key).digest('hex')

// Format: prefix_live_{random} — makes keys identifiable in logs
export const generateApiKey = () =>
  `app_live_${randomBytes(24).toString('base64url')}`

// Validate: hash incoming key, look up hash in DB
// NEVER log the raw key
```

---

## Rule 4: Service-to-Service Auth

```typescript
// Internal services validate a shared service token
const SERVICE_TOKEN = process.env.SERVICE_TOKEN
if (req.headers.authorization !== `Bearer ${SERVICE_TOKEN}`) {
  return res.status(401).json({ error: 'UNAUTHORIZED' })
}
```

- Every internal-only endpoint must validate the service token
- Service tokens are different per service — never share one token across all services
- Rotate service tokens on any suspected compromise

---

## Rule 5: Credential Encryption at Rest

```typescript
import { createCipheriv, createDecipheriv, randomBytes } from 'crypto'

// Encrypt before storing to DB
export function encrypt(plaintext: string, key: Buffer): string {
  const iv = randomBytes(12)
  const cipher = createCipheriv('aes-256-gcm', key, iv)
  const encrypted = Buffer.concat([cipher.update(plaintext, 'utf8'), cipher.final()])
  const authTag = cipher.getAuthTag()
  return `${iv.toString('hex')}:${encrypted.toString('hex')}:${authTag.toString('hex')}`
}

// Decrypt when needed
export function decrypt(ciphertext: string, key: Buffer): string {
  const [ivHex, encHex, tagHex] = ciphertext.split(':')
  const decipher = createDecipheriv('aes-256-gcm', key, Buffer.from(ivHex, 'hex'))
  decipher.setAuthTag(Buffer.from(tagHex, 'hex'))
  return decipher.update(Buffer.from(encHex, 'hex')) + decipher.final('utf8')
}
```

Rules:
- Encryption key from environment variable only — never hardcoded
- DB column naming: `*_encrypted` suffix (e.g. `api_key_encrypted`)
- Never log decrypted values

---

## Rule 6: Webhook Signature Verification

Always verify webhook signatures BEFORE processing the payload:

```typescript
// Generic HMAC-SHA256 webhook verification
import { createHmac, timingSafeEqual } from 'crypto'

export function verifyWebhookSignature(
  rawBody: Buffer,
  signature: string,
  secret: string
): boolean {
  const expected = createHmac('sha256', secret)
    .update(rawBody)
    .digest('hex')
  // Use timingSafeEqual to prevent timing attacks
  return timingSafeEqual(
    Buffer.from(signature),
    Buffer.from(expected)
  )
}
```

Rules:
- Read the raw request body as `Buffer` BEFORE any JSON parsing
- Return 400 immediately on signature mismatch — no further processing
- Use `timingSafeEqual` — never `===` for signature comparison

---

## Rule 7: Input Validation (OWASP A03)

Validate ALL inputs at the boundary (route handlers, job processors):
- Validate shape with a schema library (Zod, Joi, etc.) before any business logic
- Validate types, ranges, and lengths — not just presence
- Return 400 with specific field errors on validation failure
- Never trust `Content-Type` alone — validate the actual content

---

## Rule 8: SSRF Prevention (OWASP A10)

When making outbound HTTP requests with user-supplied URLs:

```typescript
import { URL } from 'url'

function isSafeUrl(urlString: string): boolean {
  try {
    const url = new URL(urlString)
    // Block private ranges, localhost, metadata endpoints
    const blocked = ['localhost', '127.0.0.1', '0.0.0.0', '169.254.169.254',
                     '10.', '172.16.', '192.168.', '::1', '[::1]']
    return url.protocol === 'https:' &&
           !blocked.some(b => url.hostname.startsWith(b))
  } catch {
    return false
  }
}
```

---

## Rule 9: Rate Limiting

Apply rate limiting to all public endpoints:
- Authentication endpoints: stricter limits (5 attempts/minute per IP)
- API endpoints: per-user limits based on tier
- Webhook endpoints: per-source limits
- Always return `429` with `Retry-After` header

---

## Rule 10: Monetary Data Integrity

- All monetary columns: `numeric(20,8)` or `decimal` type — never `float` or `real`
- All DB writes touching money: use transactions
- Idempotency keys on all billing operations — duplicate requests return cached result
- Never do arithmetic on floating point money values — use decimal libraries

---

## OWASP Top 10 Checklist

| # | Risk | Mitigation |
|---|---|---|
| A01 | Broken Access Control | Check authorization on every request, not just route level |
| A02 | Cryptographic Failures | AES-256-GCM for secrets, SHA-256 for keys, HTTPS everywhere |
| A03 | Injection | Parameterized queries, Zod validation, never string-concat SQL |
| A04 | Insecure Design | Threat model new features, defense-in-depth |
| A05 | Security Misconfiguration | No default creds, no debug in prod, security headers |
| A06 | Vulnerable Components | `npm audit`, keep dependencies updated |
| A07 | Auth Failures | JWT validation, session expiry, brute-force protection |
| A08 | Integrity Failures | Webhook signature verification, subresource integrity |
| A09 | Logging Failures | Log auth events, never log credentials |
| A10 | SSRF | URL allowlist or blocklist, no internal network access from user input |
