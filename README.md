# cloud-printing

Cloud PDF generation service for birthday cards.

## Security

This service uses API key authentication with optional HMAC request signing to ensure only authorized applications can generate PDFs.

### Setup

1. **Create your `.env` file**:
```bash
cp .env.example .env
```

2. **Generate secure keys**:
```bash
# Generate API key
openssl rand -hex 32

# Generate API secret (recommended)
openssl rand -hex 32
```

3. **Edit `.env` with your generated keys**:
```env
API_KEY=your-generated-key-here
API_SECRET=your-generated-secret-here
PORT=8080
```

4. **Run the server**:
```bash
go run main.go
```

The server will automatically load the `.env` file on startup.

### Environment Variables

- `API_KEY` (required): Shared secret key that clients must include in requests
- `API_SECRET` (optional): If set, enables HMAC-SHA256 request signing for additional security
- `PORT` (optional): Server port, defaults to 8080

### Authentication Methods

#### Basic API Key (Required)

All requests must include the API key in the header:

```
X-API-Key: your-api-key-here
```

#### HMAC Request Signing (Optional but Recommended)

When `API_SECRET` is set, requests must also include:

```
X-Timestamp: 1699999999
X-Signature: abc123...
```

The signature is computed as:
```
HMAC-SHA256(API_SECRET, timestamp + "." + method + "." + path + "." + body)
```

This prevents:
- Request tampering
- Replay attacks (timestamp must be within 5 minutes)
- Man-in-the-middle modifications

### Example Client Code

#### JavaScript/TypeScript

```javascript
const crypto = require('crypto');

function generateSignature(timestamp, method, path, body, secret) {
  const message = `${timestamp}.${method}.${path}.${body}`;
  return crypto.createHmac('sha256', secret)
    .update(message)
    .digest('hex');
}

async function callPrintAPI(data) {
  const apiKey = process.env.API_KEY;
  const apiSecret = process.env.API_SECRET;
  const timestamp = Math.floor(Date.now() / 1000).toString();
  const body = JSON.stringify(data);

  const headers = {
    'Content-Type': 'application/json',
    'X-API-Key': apiKey
  };

  // Add HMAC signature if secret is configured
  if (apiSecret) {
    const signature = generateSignature(timestamp, 'POST', '/api/print', body, apiSecret);
    headers['X-Timestamp'] = timestamp;
    headers['X-Signature'] = signature;
  }

  const response = await fetch('http://localhost:8080/api/print', {
    method: 'POST',
    headers,
    body
  });

  return response;
}
```

#### Python

```python
import hashlib
import hmac
import time
import json
import requests

def generate_signature(timestamp, method, path, body, secret):
    message = f"{timestamp}.{method}.{path}.{body}"
    return hmac.new(
        secret.encode(),
        message.encode(),
        hashlib.sha256
    ).hexdigest()

def call_print_api(data, api_key, api_secret=None):
    timestamp = str(int(time.time()))
    body = json.dumps(data)

    headers = {
        'Content-Type': 'application/json',
        'X-API-Key': api_key
    }

    # Add HMAC signature if secret is configured
    if api_secret:
        signature = generate_signature(timestamp, 'POST', '/api/print', body, api_secret)
        headers['X-Timestamp'] = timestamp
        headers['X-Signature'] = signature

    response = requests.post(
        'http://localhost:8080/api/print',
        headers=headers,
        data=body
    )

    return response
```

## API Endpoints

### Health Check
```
GET /health
```

### Generate Birthday Cards (Batch)
```
POST /api/print
Content-Type: application/json
X-API-Key: your-api-key-here
X-Timestamp: 1699999999 (optional, required if API_SECRET is set)
X-Signature: abc123... (optional, required if API_SECRET is set)

{
  "cards": [
    {
      "note": {
        "id": "card1",
        "name": "Alice",
        "message": "Happy Birthday! Hope you have an amazing day!",
        "timestamp": 1699999999,
        "images": ["img1", "img2"]
      },
      "images": [
        {
          "source": "https://example.com/photo1.jpg",
          "type": "url",
          "originalUrl": "https://example.com/photo1.jpg",
          "mimeType": "image/jpeg"
        }
      ],
      "formattedDate": "November 14, 2023"
    }
  ],
  "metadata": {
    "requestId": "req_123",
    "requestedBy": "webapp",
    "requestedAt": 1699999999,
    "totalCards": 1,
    "environment": "production",
    "appVersion": "1.0.0"
  }
}
```

Returns a PDF file containing all generated birthday cards.

## Project Structure

- `main.go` - Go web service
- `templates/birthday_card_base.typ` - Typst template functions
- `birthday_card.typ` - Full template with test examples
