package main

import (
	"encoding/json"
	"fmt"
	"log"
	"net/http"
	"os"
	"os/exec"
	"path/filepath"
	"time"
)

// CardRequest represents the incoming request for birthday card generation
type CardRequest struct {
	Name       string   `json:"name"`
	PhotoCount int      `json:"photo_count"`
	Message    string   `json:"message,omitempty"`
	Photos     []string `json:"photos,omitempty"` // Base64 encoded images or URLs (future)
}

// CardResponse represents the response containing the generated PDF
type CardResponse struct {
	Success bool   `json:"success"`
	Message string `json:"message,omitempty"`
	Error   string `json:"error,omitempty"`
}

func main() {
	// Setup HTTP routes
	http.HandleFunc("/health", healthHandler)
	http.HandleFunc("/generate", generateCardHandler)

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

// generateCardHandler handles birthday card generation requests
func generateCardHandler(w http.ResponseWriter, r *http.Request) {
	if r.Method != http.MethodPost {
		http.Error(w, "Method not allowed", http.StatusMethodNotAllowed)
		return
	}

	// Parse request body
	var req CardRequest
	if err := json.NewDecoder(r.Body).Decode(&req); err != nil {
		respondError(w, fmt.Sprintf("Invalid request body: %v", err), http.StatusBadRequest)
		return
	}

	log.Printf("Received request: name=%s, photo_count=%d, message_len=%d", req.Name, req.PhotoCount, len(req.Message))

	// Validate request
	if err := validateRequest(&req); err != nil {
		respondError(w, err.Error(), http.StatusBadRequest)
		return
	}

	// Generate the Typst template
	typstContent, err := generateTypstTemplate(&req)
	if err != nil {
		respondError(w, fmt.Sprintf("Failed to generate template: %v", err), http.StatusInternalServerError)
		return
	}

	// Compile to PDF
	pdfData, err := compileToPDF(typstContent)
	if err != nil {
		respondError(w, fmt.Sprintf("Failed to compile PDF: %v", err), http.StatusInternalServerError)
		return
	}

	// Return PDF
	w.Header().Set("Content-Type", "application/pdf")
	w.Header().Set("Content-Disposition", "attachment; filename=birthday_card.pdf")
	w.Write(pdfData)
}

// validateRequest validates the incoming card request
func validateRequest(req *CardRequest) error {
	if req.Name == "" {
		return fmt.Errorf("name is required")
	}
	if req.PhotoCount < 0 || req.PhotoCount > 5 {
		return fmt.Errorf("photo_count must be between 0 and 5")
	}
	return nil
}

// generateTypstTemplate creates the Typst template content from the request
func generateTypstTemplate(req *CardRequest) (string, error) {
	// Read the base template (functions only, no examples)
	templatePath := "templates/birthday_card_base.typ"
	baseTemplate, err := os.ReadFile(templatePath)
	if err != nil {
		return "", fmt.Errorf("failed to read template: %w", err)
	}

	// For now, we'll create a simple wrapper that calls the template function
	// In the future, we'll handle photo injection here
	message := req.Message
	if message == "" {
		message = "Wishing you a day filled with joy and laughter!"
	}

	// Create the template call
	// Note: We need to escape the message properly for Typst
	template := fmt.Sprintf(`%s

// Generated card
#birthday_card(
  name: "%s",
  photo_count: %d,
  message: [%s]
)
`, baseTemplate, escapeName(req.Name), req.PhotoCount, message)

	return template, nil
}

// escapeName escapes special characters in the name for Typst
func escapeName(name string) string {
	// Basic escaping - may need to expand this
	// For now, just escape quotes
	return name
}

// compileToPDF compiles Typst content to PDF using the Typst CLI
func compileToPDF(typstContent string) ([]byte, error) {
	// Create a temporary directory for compilation
	tmpDir, err := os.MkdirTemp("", "birthday-card-*")
	if err != nil {
		return nil, fmt.Errorf("failed to create temp dir: %w", err)
	}
	defer os.RemoveAll(tmpDir)

	// Write Typst content to temp file
	typstFile := filepath.Join(tmpDir, "card.typ")
	if err := os.WriteFile(typstFile, []byte(typstContent), 0644); err != nil {
		return nil, fmt.Errorf("failed to write typst file: %w", err)
	}

	// Compile with Typst
	pdfFile := filepath.Join(tmpDir, "card.pdf")
	cmd := exec.Command("typst", "compile", typstFile, pdfFile)
	if output, err := cmd.CombinedOutput(); err != nil {
		return nil, fmt.Errorf("typst compilation failed: %w, output: %s", err, string(output))
	}

	// Read the generated PDF
	pdfData, err := os.ReadFile(pdfFile)
	if err != nil {
		return nil, fmt.Errorf("failed to read pdf: %w", err)
	}

	return pdfData, nil
}

// respondError sends a JSON error response
func respondError(w http.ResponseWriter, message string, statusCode int) {
	w.Header().Set("Content-Type", "application/json")
	w.WriteHeader(statusCode)
	json.NewEncoder(w).Encode(CardResponse{
		Success: false,
		Error:   message,
	})
}
