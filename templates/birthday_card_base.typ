// Helper function to create scrapbook-style photo layout with real images
#let create_photo_group_with_images(image_paths) = {
  let photo_width = 1.1in
  let photo_height = 0.95in
  let photo_count = image_paths.len()

  // Define container dimensions based on photo count
  let container_width = if photo_count <= 3 { 3.5in } else { 3.8in }
  let container_height = if photo_count <= 3 { 1.3in } else { 1.8in }

  box(
    width: container_width,
    height: container_height,
    [
      #if photo_count == 1 {
        // Single photo - centered
        place(
          center + horizon,
          rotate(0deg,
            box(width: photo_width, height: photo_height, clip: true,
              image(image_paths.at(0), width: photo_width, height: photo_height, fit: "cover"))
          )
        )
      } else if photo_count == 2 {
        // Two photos - overlapping
        place(
          center + horizon,
          dx: -0.5in,
          rotate(-8deg,
            box(width: photo_width, height: photo_height, clip: true,
              image(image_paths.at(0), width: photo_width, height: photo_height, fit: "cover"))
          )
        )
        place(
          center + horizon,
          dx: 0.5in,
          rotate(6deg,
            box(width: photo_width, height: photo_height, clip: true,
              image(image_paths.at(1), width: photo_width, height: photo_height, fit: "cover"))
          )
        )
      } else if photo_count == 3 {
        // Three photos - scrapbook style
        place(
          top + left,
          dx: 0.2in,
          dy: 0in,
          rotate(-8deg,
            box(width: photo_width, height: photo_height, clip: true,
              image(image_paths.at(0), width: photo_width, height: photo_height, fit: "cover"))
          )
        )
        place(
          top + center,
          dx: -0.1in,
          dy: 0.15in,
          rotate(5deg,
            box(width: photo_width, height: photo_height, clip: true,
              image(image_paths.at(1), width: photo_width, height: photo_height, fit: "cover"))
          )
        )
        place(
          top + right,
          dx: -0.2in,
          dy: 0.05in,
          rotate(-5deg,
            box(width: photo_width, height: photo_height, clip: true,
              image(image_paths.at(2), width: photo_width, height: photo_height, fit: "cover"))
          )
        )
      } else if photo_count == 4 {
        // Four photos - 2x2 grid with rotations (centered)
        place(top + center, dx: -0.65in, dy: 0in, rotate(-6deg,
          box(width: photo_width, height: photo_height, clip: true,
            image(image_paths.at(0), width: photo_width, height: photo_height, fit: "cover"))))
        place(top + center, dx: 0.6in, dy: 0.05in, rotate(4deg,
          box(width: photo_width, height: photo_height, clip: true,
            image(image_paths.at(1), width: photo_width, height: photo_height, fit: "cover"))))
        place(top + center, dx: -0.7in, dy: 0.85in, rotate(5deg,
          box(width: photo_width, height: photo_height, clip: true,
            image(image_paths.at(2), width: photo_width, height: photo_height, fit: "cover"))))
        place(top + center, dx: 0.55in, dy: 0.9in, rotate(-4deg,
          box(width: photo_width, height: photo_height, clip: true,
            image(image_paths.at(3), width: photo_width, height: photo_height, fit: "cover"))))
      } else if photo_count == 5 {
        // Five photos - condensed overlapping scrapbook style (centered)
        place(top + center, dx: -1.0in, dy: 0in, rotate(-8deg,
          box(width: photo_width, height: photo_height, clip: true,
            image(image_paths.at(0), width: photo_width, height: photo_height, fit: "cover"))))
        place(top + center, dx: -0.15in, dy: 0.1in, rotate(6deg,
          box(width: photo_width, height: photo_height, clip: true,
            image(image_paths.at(1), width: photo_width, height: photo_height, fit: "cover"))))
        place(top + center, dx: 0.75in, dy: 0.05in, rotate(-5deg,
          box(width: photo_width, height: photo_height, clip: true,
            image(image_paths.at(2), width: photo_width, height: photo_height, fit: "cover"))))
        place(top + center, dx: -0.6in, dy: 0.9in, rotate(4deg,
          box(width: photo_width, height: photo_height, clip: true,
            image(image_paths.at(3), width: photo_width, height: photo_height, fit: "cover"))))
        place(top + center, dx: 0.35in, dy: 0.95in, rotate(-7deg,
          box(width: photo_width, height: photo_height, clip: true,
            image(image_paths.at(4), width: photo_width, height: photo_height, fit: "cover"))))
      }
    ]
  )
}

// Helper function to create scrapbook-style photo layout with placeholders
#let create_photo_group(photo_count) = {
  let photo_width = 1.1in
  let photo_height = 0.95in

  // Define container dimensions based on photo count
  let container_width = if photo_count <= 3 { 3.5in } else { 3.8in }
  let container_height = if photo_count <= 3 { 1.3in } else { 1.8in }

  box(
    width: container_width,
    height: container_height,
    [
      #if photo_count == 1 {
        // Single photo - centered
        place(
          center + horizon,
          rotate(0deg,
            box(width: photo_width, height: photo_height, fill: rgb("#E0E0E0"), stroke: 2pt + white,
              [#align(center + horizon, text(size: 9pt, "Photo 1"))])
          )
        )
      } else if photo_count == 2 {
        // Two photos - overlapping
        place(
          center + horizon,
          dx: -0.5in,
          rotate(-8deg,
            box(width: photo_width, height: photo_height, fill: rgb("#E0E0E0"), stroke: 2pt + white,
              [#align(center + horizon, text(size: 9pt, "Photo 1"))])
          )
        )
        place(
          center + horizon,
          dx: 0.5in,
          rotate(6deg,
            box(width: photo_width, height: photo_height, fill: rgb("#E0E0E0"), stroke: 2pt + white,
              [#align(center + horizon, text(size: 9pt, "Photo 2"))])
          )
        )
      } else if photo_count == 3 {
        // Three photos - scrapbook style
        place(
          top + left,
          dx: 0.2in,
          dy: 0in,
          rotate(-8deg,
            box(width: photo_width, height: photo_height, fill: rgb("#E0E0E0"), stroke: 2pt + white,
              [#align(center + horizon, text(size: 9pt, "Photo 1"))])
          )
        )
        place(
          top + center,
          dx: -0.1in,
          dy: 0.15in,
          rotate(5deg,
            box(width: photo_width, height: photo_height, fill: rgb("#E0E0E0"), stroke: 2pt + white,
              [#align(center + horizon, text(size: 9pt, "Photo 2"))])
          )
        )
        place(
          top + right,
          dx: -0.2in,
          dy: 0.05in,
          rotate(-5deg,
            box(width: photo_width, height: photo_height, fill: rgb("#E0E0E0"), stroke: 2pt + white,
              [#align(center + horizon, text(size: 9pt, "Photo 3"))])
          )
        )
      } else if photo_count == 4 {
        // Four photos - 2x2 grid with rotations (centered)
        place(top + center, dx: -0.65in, dy: 0in, rotate(-6deg,
          box(width: photo_width, height: photo_height, fill: rgb("#E0E0E0"), stroke: 2pt + white,
            [#align(center + horizon, text(size: 9pt, "Photo 1"))])))
        place(top + center, dx: 0.6in, dy: 0.05in, rotate(4deg,
          box(width: photo_width, height: photo_height, fill: rgb("#E0E0E0"), stroke: 2pt + white,
            [#align(center + horizon, text(size: 9pt, "Photo 2"))])))
        place(top + center, dx: -0.7in, dy: 0.85in, rotate(5deg,
          box(width: photo_width, height: photo_height, fill: rgb("#E0E0E0"), stroke: 2pt + white,
            [#align(center + horizon, text(size: 9pt, "Photo 3"))])))
        place(top + center, dx: 0.55in, dy: 0.9in, rotate(-4deg,
          box(width: photo_width, height: photo_height, fill: rgb("#E0E0E0"), stroke: 2pt + white,
            [#align(center + horizon, text(size: 9pt, "Photo 4"))])))
      } else if photo_count == 5 {
        // Five photos - condensed overlapping scrapbook style (centered)
        place(top + center, dx: -1.0in, dy: 0in, rotate(-8deg,
          box(width: photo_width, height: photo_height, fill: rgb("#E0E0E0"), stroke: 2pt + white,
            [#align(center + horizon, text(size: 9pt, "Photo 1"))])))
        place(top + center, dx: -0.15in, dy: 0.1in, rotate(6deg,
          box(width: photo_width, height: photo_height, fill: rgb("#E0E0E0"), stroke: 2pt + white,
            [#align(center + horizon, text(size: 9pt, "Photo 2"))])))
        place(top + center, dx: 0.75in, dy: 0.05in, rotate(-5deg,
          box(width: photo_width, height: photo_height, fill: rgb("#E0E0E0"), stroke: 2pt + white,
            [#align(center + horizon, text(size: 9pt, "Photo 3"))])))
        place(top + center, dx: -0.6in, dy: 0.9in, rotate(4deg,
          box(width: photo_width, height: photo_height, fill: rgb("#E0E0E0"), stroke: 2pt + white,
            [#align(center + horizon, text(size: 9pt, "Photo 4"))])))
        place(top + center, dx: 0.35in, dy: 0.95in, rotate(-7deg,
          box(width: photo_width, height: photo_height, fill: rgb("#E0E0E0"), stroke: 2pt + white,
            [#align(center + horizon, text(size: 9pt, "Photo 5"))])))
      }
    ]
  )
}

// Birthday Card Template Function - Flexible Layout
// Parameters:
//   - name: Sender's name for the signature
//   - photo_count: Number of photos to display (1-5)
//   - message: Custom message text (optional, uses default if not provided)
//   - image_paths: Array of image file paths (optional)
//   - birthday_name: Recipient's name (for "Happy Birthday {name}!")
//   - formatted_date: Date string for footer (e.g., "January 15, 2025")
#let birthday_card(name: "Friend", photo_count: 3, message: none, image_paths: none, birthday_name: "You", formatted_date: none) = {
  // Page setup - pure white background with compact margins
  set page(
    width: 5in,
    height: 7in,
    margin: 0.5in,
    fill: white,
  )

  // Set default font to Open Sans (body text), 11pt, relaxed leading
  set text(font: "Open Sans", size: 11pt, fill: rgb("#1f2937"))
  set par(leading: 0.85em, justify: false)

  // ===== HEADER SECTION =====
  // Gradient background box with emoji, title, and byline
  box(
    width: 100%,
    radius: 6pt,
    fill: gradient.linear(
      angle: 135deg,
      (rgb("#fce7f3"), 0%),    // pink-50
      (rgb("#e9d5ff"), 50%),   // purple-50
      (rgb("#dbeafe"), 100%)   // blue-50
    ),
    inset: 8pt,
    [
      #set align(center)

      // Emoji decoration
      #text(size: 18pt, "🎉")
      #v(4pt)

      // Main title with gradient effect (using Playfair Display)
      #text(
        font: "Playfair Display",
        size: 16pt,
        weight: "bold",
        fill: rgb("#ec4899"),  // pink-500 fallback
        "Happy Birthday " + birthday_name + "!"
      )
      #v(3pt)

      // Byline
      #text(
        font: "Open Sans",
        size: 9pt,
        fill: rgb("#4b5563"),  // gray-600
        [From: #text(weight: "semibold", fill: rgb("#7c3aed"), name)]  // purple-700
      )
    ]
  )

  v(10pt)

  // ===== BODY SECTION =====
  // Message content
  let message_text = if message == none {
    "Wishing you a day filled with joy and laughter!"
  } else {
    message
  }

  text(size: 11pt, fill: rgb("#1f2937"), message_text)  // gray-800

  v(10pt)

  // Photo layout - only show if images are provided
  if image_paths != none and image_paths.len() > 0 {
    v(12pt)
    align(center)[
      #create_photo_group_with_images(image_paths)
    ]
    v(10pt)
  }

  v(1fr) // Push footer to bottom

  // ===== FOOTER SECTION =====
  // Top border line
  line(length: 100%, stroke: 1.5pt + rgb("#e5e7eb"))  // gray-200
  v(8pt)

  // Signature block (right-aligned)
  align(right, [
    #set text(font: "Open Sans")

    // "With love,"
    #text(size: 9pt, style: "italic", fill: rgb("#4b5563"), "With love,")  // gray-600
    #linebreak()

    // Signature name with gradient effect
    #text(
      size: 13pt,
      weight: "bold",
      fill: rgb("#ec4899"),  // pink-500 fallback
      name
    )
    #linebreak()

    // Date (if provided)
    #if formatted_date != none {
      v(2pt)
      text(size: 8pt, fill: rgb("#9ca3af"), formatted_date)  // gray-400
      linebreak()
    }
  ])

  v(6pt)

  // Decorative emoji row
  align(center)[
    #text(size: 13pt, fill: rgb("#ec4899").transparentize(40%), "💝  ✨  🎂")
  ]
}

