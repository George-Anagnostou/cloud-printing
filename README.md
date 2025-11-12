# cloud-printing

Cloud PDF generation service for birthday cards.

## API Endpoints

### Health Check
```
GET /health
```

### Generate Birthday Card
```
POST /generate
Content-Type: application/json

{
  "name": "Alice",
  "photo_count": 3,
  "message": "Happy Birthday! Hope you have an amazing day!"
}
```

Returns a PDF file.

## Project Structure

- `main.go` - Go web service
- `templates/birthday_card_base.typ` - Typst template functions
- `birthday_card.typ` - Full template with test examples
