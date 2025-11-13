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
#let birthday_card(name: "Friend", photo_count: 3, message: none, image_paths: none) = {
  // Page setup with margins and page numbering
  set page(
    width: 5in,
    height: 7in,
    margin: (left: 0.5in, right: 0.5in, top: 0.5in, bottom: 0.6in),
    fill: rgb("#FFF5F7"),
    footer: context [
      #set text(size: 9pt, fill: rgb("#999999"))
      #align(center)[Page #counter(page).display() of #counter(page).final().first()]
    ]
  )
  set text(font: "Arial", size: 11pt)
  set par(leading: 0.65em, justify: false)

  // Header - only on first page
  place(
    top + center,
    dy: -0.5in,
    box(
      width: 5in,
      height: 1.2in,
      fill: rgb("#FFB6D9"),
      [#align(center + horizon, text(size: 28pt, weight: "bold", fill: white, "Happy Birthday!"))]
    )
  )

  v(0.9in)

  // Message
  let message_text = if message == none {
    "Wishing you a day filled with joy and laughter!"
  } else {
    message
  }

  text(size: 11pt, fill: rgb("#333333"), message_text)

  v(1fr) // Push everything below to the bottom

  // Photo layout - only show if images are provided
  if image_paths != none and image_paths.len() > 0 {
    v(0.3in)
    align(center)[
      #create_photo_group_with_images(image_paths)
    ]
    v(0.4in)
  }

  // Signature with parameterized name
  align(right, [
    #text(size: 11pt, fill: rgb("#666666"), "With love,")
    #linebreak()
    #text(size: 12pt, weight: "bold", fill: rgb("#FF69B4"), name)
  ])
}

