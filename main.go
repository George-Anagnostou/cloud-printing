package main

import (
	"context"
	"crypto/hmac"
	"crypto/sha256"
	"crypto/subtle"
	"encoding/hex"
	"encoding/json"
	"fmt"
	"io"
	"log"
	"net"
	"net/http"
	"net/url"
	"os"
	"os/exec"
	"path/filepath"
	"strconv"
	"strings"
	"time"

	"github.com/joho/godotenv"
)

const (
	// Maximum image size: 10MB
	maxImageSize = 10 * 1024 * 1024
	// HTTP client timeout for image fetching
	imageHTTPTimeout = 30 * time.Second
	// Maximum request body size: 10MB
	maxRequestBodySize = 10 * 1024 * 1024
)

// safeDialContext wraps a dialer to validate IPs before connecting (prevents SSRF TOCTOU)
func safeDialContext(ctx context.Context, network, addr string) (net.Conn, error) {
	// Extract IP from address (format is "ip:port")
	host, _, err := net.SplitHostPort(addr)
	if err != nil {
		return nil, fmt.Errorf("invalid address format: %w", err)
	}

	// Parse IP
	ip := net.ParseIP(host)
	if ip == nil {
		return nil, fmt.Errorf("invalid IP address: %s", host)
	}

	// Validate IP is not private/internal at connection time (prevents DNS rebinding)
	if ip.IsLoopback() {
		return nil, fmt.Errorf("connection to loopback address %s is forbidden", host)
	}
	if ip.IsPrivate() {
		return nil, fmt.Errorf("connection to private IP address %s is forbidden", host)
	}
	if ip.IsLinkLocalUnicast() || ip.IsLinkLocalMulticast() {
		return nil, fmt.Errorf("connection to link-local address %s is forbidden", host)
	}

	// Safe to dial - use standard dialer
	dialer := &net.Dialer{
		Timeout:   10 * time.Second,
		KeepAlive: 30 * time.Second,
	}
	return dialer.DialContext(ctx, network, addr)
}

// imageHTTPClient is a hardened HTTP client for fetching external images
var imageHTTPClient = &http.Client{
	Timeout: imageHTTPTimeout,
	Transport: &http.Transport{
		DialContext:           safeDialContext, // SSRF TOCTOU protection
		TLSHandshakeTimeout:   10 * time.Second,
		ResponseHeaderTimeout: 10 * time.Second,
		ExpectContinueTimeout: 1 * time.Second,
		MaxIdleConns:          10,
		MaxConnsPerHost:       5,
		IdleConnTimeout:       90 * time.Second,
	},
	// Disable redirects to prevent redirect-based SSRF
	CheckRedirect: func(req *http.Request, via []*http.Request) error {
		return http.ErrUseLastResponse
	},
}

// PrintRequest represents the incoming batch print request from the webapp
type PrintRequest struct {
	Cards        []CloudPrintCardData `json:"cards"`
	Metadata     CloudPrintMetadata   `json:"metadata"`
	BirthdayName string               `json:"birthdayName,omitempty"` // Recipient's name for "Happy Birthday {name}!"
}

// CloudPrintCardData represents a single card's data
type CloudPrintCardData struct {
	Note struct {
		ID        string   `json:"id"`
		Name      string   `json:"name"`
		Message   string   `json:"message"`
		Timestamp int64    `json:"timestamp"`
		Images    []string `json:"images"`
	} `json:"note"`
	Images          []ImageData `json:"images"`
	FormattedDate   string      `json:"formattedDate"`
	RenderedContent string      `json:"renderedContent,omitempty"`
}

// ImageData represents image information
type ImageData struct {
	Source      string `json:"source"`
	Type        string `json:"type"` // "url" or "base64"
	OriginalURL string `json:"originalUrl,omitempty"`
	MimeType    string `json:"mimeType,omitempty"`
}

// CloudPrintMetadata represents request metadata
type CloudPrintMetadata struct {
	RequestID   string `json:"requestId"`
	RequestedBy string `json:"requestedBy,omitempty"`
	RequestedAt int64  `json:"requestedAt"`
	TotalCards  int    `json:"totalCards"`
	Environment string `json:"environment"`
	AppVersion  string `json:"appVersion,omitempty"`
}

func main() {
	// Load .env file if it exists (silently ignore if not found)
	if err := godotenv.Load(); err != nil {
		log.Println("No .env file found, using environment variables")
	} else {
		log.Println("Loaded configuration from .env file")
	}

	// Verify security configuration
	apiKey := os.Getenv("API_KEY")
	apiSecret := os.Getenv("API_SECRET")

	if apiKey == "" {
		log.Fatal("API_KEY environment variable is required for security")
	}

	if apiSecret != "" {
		log.Println("HMAC request signing is enabled")
	} else {
		log.Println("WARNING: API_SECRET not set - HMAC signing disabled (basic API key auth only)")
	}

	// Setup HTTP routes with authentication middleware
	http.HandleFunc("/health", healthHandler)
	http.HandleFunc("/api/print", authMiddleware(printHandler))

	// Start server
	port := os.Getenv("PORT")
	if port == "" {
		port = "8080"
	}

	log.Printf("Starting cloud printing service on port %s", port)
	if err := http.ListenAndServe(":"+port, nil); err != nil {
		log.Fatalf("Failed to start server: %v", err)
	}
}

// authMiddleware validates API key and optionally HMAC signature
func authMiddleware(next http.HandlerFunc) http.HandlerFunc {
	return func(w http.ResponseWriter, r *http.Request) {
		// Limit request body size to prevent DoS attacks
		r.Body = http.MaxBytesReader(w, r.Body, maxRequestBodySize)

		apiKey := os.Getenv("API_KEY")
		apiSecret := os.Getenv("API_SECRET")

		// Check API key in header
		providedKey := r.Header.Get("X-API-Key")
		if providedKey == "" {
			log.Printf("Authentication failed: Missing X-API-Key header from %s", r.RemoteAddr)
			http.Error(w, "Unauthorized: Missing API key", http.StatusUnauthorized)
			return
		}

		// Constant-time comparison to prevent timing attacks
		if subtle.ConstantTimeCompare([]byte(providedKey), []byte(apiKey)) != 1 {
			log.Printf("Authentication failed: Invalid API key from %s", r.RemoteAddr)
			http.Error(w, "Unauthorized: Invalid API key", http.StatusUnauthorized)
			return
		}

		// If API_SECRET is set, validate HMAC signature
		if apiSecret != "" {
			if err := validateHMACSignature(r, apiSecret); err != nil {
				log.Printf("HMAC validation failed from %s: %v", r.RemoteAddr, err)
				http.Error(w, fmt.Sprintf("Unauthorized: %v", err), http.StatusUnauthorized)
				return
			}
		}

		// Authentication successful
		next(w, r)
	}
}

// validateHMACSignature verifies the HMAC signature of the request
func validateHMACSignature(r *http.Request, secret string) error {
	// Get signature from header
	providedSig := r.Header.Get("X-Signature")
	if providedSig == "" {
		return fmt.Errorf("missing X-Signature header")
	}

	// Get timestamp from header
	timestamp := r.Header.Get("X-Timestamp")
	if timestamp == "" {
		return fmt.Errorf("missing X-Timestamp header")
	}

	// Verify timestamp is recent (within 5 minutes) to prevent replay attacks
	ts, err := strconv.ParseInt(timestamp, 10, 64)
	if err != nil {
		return fmt.Errorf("invalid timestamp format")
	}

	now := time.Now().Unix()
	if now-ts > 300 || ts-now > 60 {
		return fmt.Errorf("timestamp too old or in future (possible replay attack)")
	}

	// Read body for signing
	body, err := io.ReadAll(r.Body)
	if err != nil {
		return fmt.Errorf("failed to read request body")
	}
	// Restore body for handler to read
	r.Body = io.NopCloser(strings.NewReader(string(body)))

	// Compute expected signature: HMAC-SHA256(timestamp + method + path + body)
	message := fmt.Sprintf("%s.%s.%s.%s", timestamp, r.Method, r.URL.Path, string(body))
	mac := hmac.New(sha256.New, []byte(secret))
	mac.Write([]byte(message))
	expectedSig := hex.EncodeToString(mac.Sum(nil))

	// Constant-time comparison
	if subtle.ConstantTimeCompare([]byte(providedSig), []byte(expectedSig)) != 1 {
		return fmt.Errorf("invalid signature")
	}

	return nil
}

// healthHandler returns a simple health check response
func healthHandler(w http.ResponseWriter, r *http.Request) {
	if r.Method != http.MethodGet {
		http.Error(w, "Method not allowed", http.StatusMethodNotAllowed)
		return
	}

	w.Header().Set("Content-Type", "application/json")
	json.NewEncoder(w).Encode(map[string]string{
		"status": "healthy",
		"time":   time.Now().Format(time.RFC3339),
	})
}

// printHandler handles batch print requests from the webapp
func printHandler(w http.ResponseWriter, r *http.Request) {
	startTime := time.Now()

	if r.Method != http.MethodPost {
		http.Error(w, "Method not allowed", http.StatusMethodNotAllowed)
		return
	}

	// Parse request body
	var req PrintRequest
	if err := json.NewDecoder(r.Body).Decode(&req); err != nil {
		log.Printf("Error parsing request: %v", err)
		http.Error(w, fmt.Sprintf("Invalid request body: %v", err), http.StatusBadRequest)
		return
	}

	log.Printf("Received print request: requestId=%s, totalCards=%d", req.Metadata.RequestID, req.Metadata.TotalCards)

	// Validate request
	if err := validatePrintRequest(&req); err != nil {
		log.Printf("Validation error: %v", err)
		http.Error(w, err.Error(), http.StatusBadRequest)
		return
	}

	// Create a temporary directory for images and compilation
	tmpDir, err := os.MkdirTemp("", "birthday-card-*")
	if err != nil {
		log.Printf("Failed to create temp dir: %v", err)
		http.Error(w, fmt.Sprintf("Failed to create temp dir: %v", err), http.StatusInternalServerError)
		return
	}
	defer os.RemoveAll(tmpDir)

	// Generate the Typst template for all cards
	typstContent, err := generateBatchTypstTemplate(&req, tmpDir)
	if err != nil {
		log.Printf("Template generation error: %v", err)
		http.Error(w, fmt.Sprintf("Failed to generate template: %v", err), http.StatusInternalServerError)
		return
	}

	// Compile to PDF
	pdfData, err := compileToPDF(typstContent, tmpDir)
	if err != nil {
		log.Printf("PDF compilation error: %v", err)
		http.Error(w, fmt.Sprintf("Failed to compile PDF: %v", err), http.StatusInternalServerError)
		return
	}

	processingTime := time.Since(startTime).Milliseconds()
	log.Printf("Successfully generated PDF: requestId=%s, cards=%d, size=%d bytes, time=%d ms",
		req.Metadata.RequestID, len(req.Cards), len(pdfData), processingTime)

	// Return PDF directly
	filename := fmt.Sprintf("birthday-cards-%s.pdf", req.Metadata.RequestID)
	w.Header().Set("Content-Type", "application/pdf")
	w.Header().Set("Content-Disposition", fmt.Sprintf("attachment; filename=%s", filename))
	w.Header().Set("X-Processing-Time-Ms", fmt.Sprintf("%d", processingTime))
	w.Write(pdfData)
}

// validatePrintRequest validates the incoming print request
func validatePrintRequest(req *PrintRequest) error {
	if req.Metadata.RequestID == "" {
		return fmt.Errorf("metadata.requestId is required")
	}
	if len(req.Cards) == 0 {
		return fmt.Errorf("at least one card is required")
	}
	for i, card := range req.Cards {
		if card.Note.Name == "" {
			return fmt.Errorf("card %d: note.name is required", i)
		}
		if card.Note.Message == "" {
			return fmt.Errorf("card %d: note.message is required", i)
		}
		if len(card.Images) > 5 {
			return fmt.Errorf("card %d: maximum 5 images allowed", i)
		}
	}
	return nil
}

// generateBatchTypstTemplate creates the Typst template for all cards in the batch
func generateBatchTypstTemplate(req *PrintRequest, tmpDir string) (string, error) {
	// Read the base template (functions only, no examples)
	templatePath := "templates/birthday_card_base.typ"
	baseTemplate, err := os.ReadFile(templatePath)
	if err != nil {
		return "", fmt.Errorf("failed to read template: %w", err)
	}

	// Get birthday name from request (defaults to "You" if not provided)
	birthdayName := req.BirthdayName
	if birthdayName == "" {
		birthdayName = "You"
	}

	var builder strings.Builder
	builder.Write(baseTemplate)
	builder.WriteString("\n\n// Generated cards\n")

	// Generate a card for each note
	for i, card := range req.Cards {
		// Fetch images and save to temp directory
		imagePaths := []string{}
		for imgIdx, imageData := range card.Images {
			if imgIdx >= 5 {
				break // Max 5 images
			}

			log.Printf("Fetching image %d for card %d: %s", imgIdx+1, i+1, imageData.Source)

			imageBytes, err := fetchImage(imageData)
			if err != nil {
				log.Printf("Warning: Failed to fetch image %d for card %d: %v", imgIdx+1, i+1, err)
				continue // Skip this image but continue with others
			}

			// Determine file extension from mime type or URL
			ext := ".jpg"
			if imageData.MimeType != "" {
				if strings.Contains(imageData.MimeType, "png") {
					ext = ".png"
				} else if strings.Contains(imageData.MimeType, "gif") {
					ext = ".gif"
				} else if strings.Contains(imageData.MimeType, "webp") {
					ext = ".webp"
				}
			}

			// Save image to temp directory
			imagePath := filepath.Join(tmpDir, fmt.Sprintf("card_%d_image_%d%s", i, imgIdx, ext))
			if err := os.WriteFile(imagePath, imageBytes, 0644); err != nil {
				log.Printf("Warning: Failed to save image %d for card %d: %v", imgIdx+1, i+1, err)
				continue
			}

			imagePaths = append(imagePaths, imagePath)
			log.Printf("Successfully saved image %d for card %d: %s (%d bytes)", imgIdx+1, i+1, imagePath, len(imageBytes))
		}

		// Convert markdown to Typst markup
		message := markdownToTypst(card.Note.Message)

		// Add page break between cards (except for first card)
		if i > 0 {
			builder.WriteString("\n#pagebreak()\n\n")
		}

		// Generate card with actual images
		// Build image paths array for Typst
		imagePathsTypst := "none"
		if len(imagePaths) > 0 {
			var pathsList []string
			for _, imgPath := range imagePaths {
				// Use just the filename since we're in the same directory
				filename := filepath.Base(imgPath)
				pathsList = append(pathsList, fmt.Sprintf(`"%s"`, filename))
			}
			imagePathsTypst = fmt.Sprintf("(%s,)", strings.Join(pathsList, ", "))
		}

		// Format the date parameter (use formatted_date if available)
		dateParam := "none"
		if card.FormattedDate != "" {
			dateParam = fmt.Sprintf(`"%s"`, escapeTypstString(card.FormattedDate))
		}

		builder.WriteString(fmt.Sprintf(`#birthday_card(
  name: "%s",
  photo_count: %d,
  message: [
%s
  ],
  image_paths: %s,
  birthday_name: "%s",
  formatted_date: %s
)
`, escapeTypstString(card.Note.Name), len(imagePaths), message, imagePathsTypst, escapeTypstString(birthdayName), dateParam))
	}

	return builder.String(), nil
}

// fetchImage downloads an image from a URL and returns the data
// Includes SSRF protection: validates URLs and blocks private/internal IPs
func fetchImage(imageData ImageData) ([]byte, error) {
	if imageData.Type == "url" {
		// Validate URL to prevent SSRF attacks
		if err := validateImageURL(imageData.Source); err != nil {
			return nil, fmt.Errorf("invalid image URL: %w", err)
		}

		// Use hardened HTTP client with SSRF TOCTOU protection
		resp, err := imageHTTPClient.Get(imageData.Source)
		if err != nil {
			return nil, fmt.Errorf("failed to fetch image: %w", err)
		}
		defer resp.Body.Close()

		// Reject redirects for security
		if resp.StatusCode >= 300 && resp.StatusCode < 400 {
			return nil, fmt.Errorf("redirects not allowed for security reasons (status %d)", resp.StatusCode)
		}

		if resp.StatusCode != http.StatusOK {
			return nil, fmt.Errorf("failed to fetch image: status %d", resp.StatusCode)
		}

		// Limit response size to prevent memory exhaustion
		limitedReader := io.LimitReader(resp.Body, maxImageSize)
		data, err := io.ReadAll(limitedReader)
		if err != nil {
			return nil, fmt.Errorf("failed to read image data: %w", err)
		}

		// Check if we hit the size limit
		if len(data) >= maxImageSize {
			return nil, fmt.Errorf("image too large (max %d bytes)", maxImageSize)
		}

		return data, nil
	}

	// TODO: Handle base64 images
	return nil, fmt.Errorf("unsupported image type: %s", imageData.Type)
}

// validateImageURL validates that a URL is safe to fetch (SSRF protection)
func validateImageURL(urlStr string) error {
	// Parse URL
	parsedURL, err := url.Parse(urlStr)
	if err != nil {
		return fmt.Errorf("invalid URL format: %w", err)
	}

	// Only allow http and https schemes
	if parsedURL.Scheme != "http" && parsedURL.Scheme != "https" {
		return fmt.Errorf("only http and https schemes allowed, got: %s", parsedURL.Scheme)
	}

	// Extract hostname
	host := parsedURL.Hostname()
	if host == "" {
		return fmt.Errorf("URL must have a host")
	}

	// Resolve hostname to IP addresses
	ips, err := net.LookupIP(host)
	if err != nil {
		return fmt.Errorf("failed to resolve host: %w", err)
	}

	if len(ips) == 0 {
		return fmt.Errorf("host did not resolve to any IP addresses")
	}

	// Check all resolved IPs - block private/internal addresses
	for _, ip := range ips {
		if ip.IsLoopback() {
			return fmt.Errorf("access to loopback addresses not allowed: %s", ip.String())
		}
		if ip.IsPrivate() {
			return fmt.Errorf("access to private IP addresses not allowed: %s", ip.String())
		}
		if ip.IsLinkLocalUnicast() || ip.IsLinkLocalMulticast() {
			return fmt.Errorf("access to link-local addresses not allowed: %s", ip.String())
		}
	}

	return nil
}

// markdownToTypst converts markdown text to Typst markup
func markdownToTypst(markdown string) string {
	text := markdown

	// Convert markdown headers to Typst headers
	text = strings.ReplaceAll(text, "### ", "=== ")
	text = strings.ReplaceAll(text, "## ", "== ")
	text = strings.ReplaceAll(text, "# ", "= ")

	// Convert bold: **text** or __text__ to Typst *text*
	// Note: This is a simple regex-free approach
	text = strings.ReplaceAll(text, "**", "*")
	text = strings.ReplaceAll(text, "__", "*")

	// Italic in markdown (_text_) is already compatible with Typst (_text_)

	// Lists in markdown (- item) are compatible with Typst
	// Typst uses - for unordered lists, same as markdown

	return text
}

// escapeTypstString escapes special characters for Typst strings
func escapeTypstString(s string) string {
	// Escape backslashes FIRST, then quotes (order matters!)
	// This prevents issues with names like "John\Smith" or "Test\"Quote"
	s = strings.ReplaceAll(s, `\`, `\\`)
	s = strings.ReplaceAll(s, `"`, `\"`)
	return s
}

// compileToPDF compiles Typst content to PDF using the Typst CLI
func compileToPDF(typstContent string, tmpDir string) ([]byte, error) {
	// Create context with 60 second timeout to prevent hanging
	ctx, cancel := context.WithTimeout(context.Background(), 60*time.Second)
	defer cancel()

	// Write Typst content to temp file
	typstFile := filepath.Join(tmpDir, "card.typ")
	if err := os.WriteFile(typstFile, []byte(typstContent), 0644); err != nil {
		return nil, fmt.Errorf("failed to write typst file: %w", err)
	}

	// Compile with Typst (working directory is tmpDir so images can be found)
	pdfFile := filepath.Join(tmpDir, "card.pdf")
	cmd := exec.CommandContext(ctx, "typst", "compile", typstFile, pdfFile)
	cmd.Dir = tmpDir // Set working directory so relative image paths work
	output, err := cmd.CombinedOutput()

	// Check if compilation timed out
	if ctx.Err() == context.DeadlineExceeded {
		return nil, fmt.Errorf("typst compilation timed out after 60 seconds")
	}

	if err != nil {
		return nil, fmt.Errorf("typst compilation failed: %w, output: %s", err, string(output))
	}

	// Read the generated PDF
	pdfData, err := os.ReadFile(pdfFile)
	if err != nil {
		return nil, fmt.Errorf("failed to read pdf: %w", err)
	}

	return pdfData, nil
}
