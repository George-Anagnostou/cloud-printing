package main

import (
	"encoding/json"
	"fmt"
	"io"
	"log"
	"net/http"
	"os"
	"os/exec"
	"path/filepath"
	"strings"
	"time"
)

// PrintRequest represents the incoming batch print request from the webapp
type PrintRequest struct {
	Cards    []CloudPrintCardData `json:"cards"`
	Metadata CloudPrintMetadata   `json:"metadata"`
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
	// Setup HTTP routes
	http.HandleFunc("/health", healthHandler)
	http.HandleFunc("/api/print", printHandler)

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

		builder.WriteString(fmt.Sprintf(`#birthday_card(
  name: "%s",
  photo_count: %d,
  message: [
%s
  ],
  image_paths: %s
)
`, escapeTypstString(card.Note.Name), len(imagePaths), message, imagePathsTypst))
	}

	return builder.String(), nil
}

// fetchImage downloads an image from a URL and returns the data
func fetchImage(imageData ImageData) ([]byte, error) {
	if imageData.Type == "url" {
		// Fetch image from URL
		resp, err := http.Get(imageData.Source)
		if err != nil {
			return nil, fmt.Errorf("failed to fetch image: %w", err)
		}
		defer resp.Body.Close()

		if resp.StatusCode != http.StatusOK {
			return nil, fmt.Errorf("failed to fetch image: status %d", resp.StatusCode)
		}

		data, err := io.ReadAll(resp.Body)
		if err != nil {
			return nil, fmt.Errorf("failed to read image data: %w", err)
		}

		return data, nil
	}

	// TODO: Handle base64 images
	return nil, fmt.Errorf("unsupported image type: %s", imageData.Type)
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
	// Escape quotes in strings (used for name parameter)
	s = strings.ReplaceAll(s, `"`, `\"`)
	return s
}

// compileToPDF compiles Typst content to PDF using the Typst CLI
func compileToPDF(typstContent string, tmpDir string) ([]byte, error) {
	// Write Typst content to temp file
	typstFile := filepath.Join(tmpDir, "card.typ")
	if err := os.WriteFile(typstFile, []byte(typstContent), 0644); err != nil {
		return nil, fmt.Errorf("failed to write typst file: %w", err)
	}

	// Compile with Typst (working directory is tmpDir so images can be found)
	pdfFile := filepath.Join(tmpDir, "card.pdf")
	cmd := exec.Command("typst", "compile", typstFile, pdfFile)
	cmd.Dir = tmpDir // Set working directory so relative image paths work
	output, err := cmd.CombinedOutput()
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

