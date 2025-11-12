// Birthday Card Template Function
// Parameters:
//   - name: Sender's name for the signature
//   - photo_count: Number of photos to display (1-5)
#let birthday_card(name: "Friend", photo_count: 3) = {
  // Page setup
  set page(width: 5in, height: 7in, margin: 0pt, fill: rgb("#FFF5F7"))
  set text(font: "Arial", size: 12pt)

  // Header
  box(
    width: 100%,
    height: 1.3in,
    fill: rgb("#FFB6D9"),
    [#align(center + horizon, text(size: 32pt, weight: "bold", fill: white, "Happy Birthday!"))]
  )

  v(0.3in)

  // Message
  align(center, text(size: 14pt, fill: rgb("#333333"), "Wishing you a day filled with\njoy and laughter!"))

  v(0.25in)

  // Dynamic Photo Layout
  set align(center)
  v(-0.1in)

  // Calculate container height based on photo count
  let container_height = if photo_count <= 3 { 1.3in } else { 1.8in }

  box(
    width: 3.5in,
    height: container_height,
    [
      #if photo_count == 1 {
        // Single photo - centered
        place(
          center + horizon,
          rotate(0deg,
            box(width: 1.4in, height: 1.2in, fill: rgb("#E0E0E0"), stroke: 2pt + white,
              [#align(center + horizon, text(size: 9pt, "Photo 1"))])
          )
        )
      } else if photo_count == 2 {
        // Two photos - overlapping
        place(
          center + horizon,
          dx: -0.5in,
          rotate(-8deg,
            box(width: 1.3in, height: 1.1in, fill: rgb("#E0E0E0"), stroke: 2pt + white,
              [#align(center + horizon, text(size: 9pt, "Photo 1"))])
          )
        )
        place(
          center + horizon,
          dx: 0.5in,
          rotate(6deg,
            box(width: 1.3in, height: 1.1in, fill: rgb("#E0E0E0"), stroke: 2pt + white,
              [#align(center + horizon, text(size: 9pt, "Photo 2"))])
          )
        )
      } else if photo_count == 3 {
        // Three photos - original scrapbook style
        place(
          top + left,
          dx: 0.2in,
          dy: 0in,
          rotate(-8deg,
            box(width: 1.2in, height: 1in, fill: rgb("#E0E0E0"), stroke: 2pt + white,
              [#align(center + horizon, text(size: 9pt, "Photo 1"))])
          )
        )
        place(
          top + center,
          dx: -0.1in,
          dy: 0.15in,
          rotate(5deg,
            box(width: 1.2in, height: 1in, fill: rgb("#E0E0E0"), stroke: 2pt + white,
              [#align(center + horizon, text(size: 9pt, "Photo 2"))])
          )
        )
        place(
          top + right,
          dx: -0.2in,
          dy: 0.05in,
          rotate(-5deg,
            box(width: 1.2in, height: 1in, fill: rgb("#E0E0E0"), stroke: 2pt + white,
              [#align(center + horizon, text(size: 9pt, "Photo 3"))])
          )
        )
      } else if photo_count == 4 {
        // Four photos - 2x2 grid with rotations (centered)
        place(top + center, dx: -0.65in, dy: 0in, rotate(-6deg,
          box(width: 1.1in, height: 0.9in, fill: rgb("#E0E0E0"), stroke: 2pt + white,
            [#align(center + horizon, text(size: 9pt, "Photo 1"))])))
        place(top + center, dx: 0.6in, dy: 0.05in, rotate(4deg,
          box(width: 1.1in, height: 0.9in, fill: rgb("#E0E0E0"), stroke: 2pt + white,
            [#align(center + horizon, text(size: 9pt, "Photo 2"))])))
        place(top + center, dx: -0.7in, dy: 0.85in, rotate(5deg,
          box(width: 1.1in, height: 0.9in, fill: rgb("#E0E0E0"), stroke: 2pt + white,
            [#align(center + horizon, text(size: 9pt, "Photo 3"))])))
        place(top + center, dx: 0.55in, dy: 0.9in, rotate(-4deg,
          box(width: 1.1in, height: 0.9in, fill: rgb("#E0E0E0"), stroke: 2pt + white,
            [#align(center + horizon, text(size: 9pt, "Photo 4"))])))
      } else if photo_count == 5 {
        // Five photos - condensed overlapping scrapbook style (centered)
        place(top + center, dx: -1.0in, dy: 0in, rotate(-8deg,
          box(width: 1.0in, height: 0.85in, fill: rgb("#E0E0E0"), stroke: 2pt + white,
            [#align(center + horizon, text(size: 9pt, "Photo 1"))])))
        place(top + center, dx: -0.15in, dy: 0.1in, rotate(6deg,
          box(width: 1.0in, height: 0.85in, fill: rgb("#E0E0E0"), stroke: 2pt + white,
            [#align(center + horizon, text(size: 9pt, "Photo 2"))])))
        place(top + center, dx: 0.75in, dy: 0.05in, rotate(-5deg,
          box(width: 1.0in, height: 0.85in, fill: rgb("#E0E0E0"), stroke: 2pt + white,
            [#align(center + horizon, text(size: 9pt, "Photo 3"))])))
        place(top + center, dx: -0.6in, dy: 0.9in, rotate(4deg,
          box(width: 1.0in, height: 0.85in, fill: rgb("#E0E0E0"), stroke: 2pt + white,
            [#align(center + horizon, text(size: 9pt, "Photo 4"))])))
        place(top + center, dx: 0.35in, dy: 0.95in, rotate(-7deg,
          box(width: 1.0in, height: 0.85in, fill: rgb("#E0E0E0"), stroke: 2pt + white,
            [#align(center + horizon, text(size: 9pt, "Photo 5"))])))
      }
    ]
  )
  set align(left)

  v(0.5in)

  // Signature with parameterized name
  align(right + bottom, [
    #text(size: 11pt, fill: rgb("#666666"), "With love,")
    #linebreak()
    #text(size: 12pt, weight: "bold", fill: rgb("#FF69B4"), name)
  ])
}

// Example usage - Default call with 3 photos
#birthday_card(name: "Your Friend", photo_count: 1)
#birthday_card(name: "Your Friend", photo_count: 2)
#birthday_card(name: "Your Friend", photo_count: 3)
#birthday_card(name: "Your Friend", photo_count: 4)
#birthday_card(name: "Your Friend", photo_count: 5)
