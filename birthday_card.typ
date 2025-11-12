// Helper function to create scrapbook-style photo layout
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
#let birthday_card(name: "Friend", photo_count: 3, message: none) = {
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

  // Photo layout - using scrapbook style
  v(0.3in)

  if photo_count > 0 {
    align(center)[
      #create_photo_group(photo_count)
    ]
  }

  v(0.4in)

  // Signature with parameterized name
  align(right, [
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

#pagebreak()

// Long-form card test - Medium length
#birthday_card(
  name: "Sarah",
  photo_count: 3,
  message: [
    Dear Friend,

    I wanted to take a moment on your special day to tell you just how much you mean to me. Over the years, we've shared countless memories together—from late-night conversations about our dreams and fears, to spontaneous road trips where we got hopelessly lost but somehow found our way back, laughing the entire time.

    You've been there for me through thick and thin, celebrating my victories and holding my hand through my struggles. Your kindness, humor, and unwavering support have made such a profound impact on my life. I don't think I tell you often enough how grateful I am to have you in my corner.

    As you celebrate another year of life, I hope you know that you deserve all the happiness, success, and love that the world has to offer. May this year bring you closer to your dreams, surround you with people who cherish you as much as I do, and fill your days with moments that take your breath away.

    Here's to you, to us, and to many more years of friendship, laughter, and unforgettable adventures together. Thank you for being you.

    Happy Birthday, my dear friend. You are truly one of a kind.
  ]
)

#pagebreak()

// Very long-form card test - Extreme length
#birthday_card(
  name: "Michael",
  photo_count: 5,
  message: [
    My Dearest Friend,

    As I sit down to write this birthday message to you, I find myself overwhelmed with gratitude and nostalgia. Where do I even begin? How do I possibly capture in words the depth of our friendship and what you mean to me?

    I remember the first day we met like it was yesterday. You walked into that coffee shop with your characteristic smile, and somehow I knew that meeting you would change my life. And it did—in ways I could never have imagined. From that moment on, you became not just a friend, but family.

    Over the years, we've been through so much together. We've celebrated the highest highs—your graduation, that incredible job offer you worked so hard for, the day you finally took that leap of faith and pursued your passion. I've watched you grow into the amazing person you are today, and I couldn't be more proud.

    But we've also weathered the storms together. I remember holding your hand through difficult times, and you holding mine. Through heartbreaks and disappointments, through losses and setbacks, we've been there for each other. Those moments, as painful as they were, only strengthened our bond.

    What I cherish most about our friendship is the authenticity we share. With you, I never have to pretend or put on a mask. You've seen me at my best and my worst, and you've loved me through it all. You challenge me to be better, to think deeper, to love harder. You inspire me with your courage, your compassion, and your unwavering commitment to your values.

    I think about all our adventures—the spontaneous trips, the late-night philosophical discussions, the inside jokes that still make us laugh until our sides hurt. Each memory is a treasure I hold dear in my heart.

    As you celebrate another year of life today, I want you to know how special you are. Not just to me, but to everyone whose life you've touched. Your kindness ripples out into the world in ways you probably don't even realize. You make people feel seen, heard, and valued. That's a rare and beautiful gift.

    This year, I hope you take time to celebrate yourself—not just today, but every day. You deserve all the joy, love, and success that life has to offer. May this year bring you closer to your dreams, surround you with love, fill your days with laughter, and remind you constantly of how incredible you are.

    Thank you for being you. Thank you for your friendship. Thank you for making the world—and my life—infinitely better just by being in it.

    Here's to another year of adventures, growth, love, and unforgettable moments together. I can't wait to see what this year brings for you.

    With all my love and admiration,

    Happy Birthday, my dear friend. You are a gift to this world.
  ]
)
