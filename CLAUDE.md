# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

Go web service that generates birthday card PDFs from batch requests. Uses Typst for PDF templating, supports 1-5 images per card in scrapbook layouts, and returns PDFs directly (no cloud storage). Single-file architecture in `main.go` (~450 lines).

## Commands

```bash
# Run server (auto-loads .env, defaults to :8080)
go run main.go

# Setup (first time only)
cp .env.example .env
openssl rand -hex 32  # Generate API_KEY for .env
openssl rand -hex 32  # Generate API_SECRET for .env (optional but recommended)

# Test endpoints
curl http://localhost:8080/health
curl -X POST http://localhost:8080/api/print \
  -H "Content-Type: application/json" \
  -H "X-API-Key: $(grep API_KEY .env | cut -d= -f2)" \
  -d @- --output test.pdf << 'EOF'
{"birthdayName":"Jane","cards":[{"note":{"id":"test-1","name":"Test User","message":"Happy Birthday!","timestamp":1699564234567,"images":[]},"images":[],"formattedDate":"Nov 12, 2025"}],"metadata":{"requestId":"test-123","requestedAt":1699564500000,"totalCards":1,"environment":"development"}}
EOF
```

## Dependencies

- **Runtime**: Typst CLI tool (must be in PATH) - handles PDF compilation
- **Go module**: `github.com/joho/godotenv` - .env file loading only

## Architecture

**Request Pipeline**: `authMiddleware` → `printHandler` → `generateBatchTypstTemplate` → `compileToPDF` → binary PDF response

### Critical Flow Details

**Authentication** (main.go:100-132):
- Two-tier: API key (required) + HMAC signing (if `API_SECRET` set)
- HMAC formula: `HMAC-SHA256(secret, timestamp + "." + method + "." + path + "." + body)`
- Timestamp must be within 5 minutes (replay attack prevention)
- Body is read once, then restored via `io.NopCloser` for handler use
- All comparisons use `subtle.ConstantTimeCompare` (timing attack protection)

**Image Pipeline** (main.go:281-442):
- Images fetched with SSRF protection during template generation (not during validation)
- URL validation: only http/https, blocks localhost/private/link-local IPs
- HTTP client timeout: 30 seconds, redirects disabled for security
- Size limit: 10MB max per image to prevent memory exhaustion
- Saved as `card_{cardIndex}_image_{imgIndex}.{ext}` in temp dir
- File extension determined from `mimeType` field (png/gif/webp) or defaults to jpg
- Failed fetches log warning but continue (graceful degradation)
- Base64 support is TODO (see main.go:440)

**Typst Integration** (main.go:281-366, 424-447):
- Base template (`templates/birthday_card_base.typ`) provides layout functions only
- Generated template = base template + card iterations with `#birthday_card()` calls
- Image paths passed as Typst array with **trailing comma**: `("file1.jpg", "file2.png",)` or `none`
- Markdown→Typst conversion is simple replacement: `**` → `*`, headers `#` → `=`
- Compilation happens in temp dir (working directory set via `cmd.Dir`) so relative paths work
- Cards separated by `#pagebreak()` between iterations

**Temp Directory Management**:
- Created via `os.MkdirTemp("", "birthday-card-*")` per request
- Cleanup via `defer os.RemoveAll(tmpDir)` - happens even on errors
- Contains: downloaded images, `card.typ` source, `card.pdf` output

## Code Organization

All logic in `main.go`:
- Lines 1-23: Imports and package
- Lines 25-30: Constants (max image size, HTTP timeout)
- Lines 32-69: Type definitions (PrintRequest with birthdayName, CloudPrintCardData, ImageData, CloudPrintMetadata)
- Lines 71-107: Server initialization and startup
- Lines 109-189: Authentication (middleware + HMAC validation)
- Lines 191-203: Health check handler
- Lines 205-266: Main print handler
- Lines 268-288: Request validation
- Lines 290-390: Typst template generation (includes image fetching, uses req.BirthdayName)
- Lines 392-487: Image fetching with SSRF protection (validateImageURL helper)
- Lines 489-509: Markdown to Typst conversion
- Lines 511-516: String escaping for Typst
- Lines 518-542: PDF compilation

Typst template in `templates/birthday_card_base.typ`:
- Lines 1-105: `create_photo_group_with_images()` - layouts for 1-5 real images
- Lines 107-210: `create_photo_group()` - placeholder version (not used in production)
- Lines 212-333: `#birthday_card()` function - main template with parameters (name, message, image_paths, birthday_name, formatted_date)

## Critical Gotchas

**When modifying authentication:**
- Must preserve body restore pattern (line 165) or printHandler will read empty body
- HMAC message format is order-sensitive: timestamp, method, path, body with dots

**When modifying Typst generation:**
- Image paths must be filenames only (not full paths) - see line 348
- Typst arrays need trailing comma even for single element: `("img.jpg",)` not `("img.jpg")`
- String escaping only handles quotes: `"` → `\"` (line 419) - markup goes in content blocks

**When modifying image handling:**
- SSRF protection in `validateImageURL` blocks private/internal IPs (lines 444-487)
- URL validation happens before fetch - only http/https allowed
- Redirects are blocked for security (lines 416-419)
- Extension detection is inline (lines 321-329) - no helper function
- Max 5 images enforced in validation (line 283) AND template (line 308)
- Image indices are zero-based in filenames but one-based in logs
- 10MB size limit per image enforced (lines 426-435)

**When testing:**
- Must have Typst CLI in PATH or compilation silently fails
- API_KEY required in .env or server won't start (fatal error line 74)
- HMAC signatures expire in 5 minutes (lines 155-157)

## Reference Documentation

- Full API spec: `CLOUD_PRINT_SERVICE_SPEC.md` (570 lines, includes webapp integration)
- README.md has auth examples in JavaScript and Python with HMAC implementation
