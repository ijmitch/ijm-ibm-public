#!/bin/bash

# build-standalone.sh
# Builds a standalone HTML presentation from index.html and slides.md
# Usage: ./build-standalone.sh [presentation-directory]

set -e

# Configuration
PRESENTATION_DIR="${1:-.}"
INDEX_FILE="$PRESENTATION_DIR/index.html"
SLIDES_FILE="$PRESENTATION_DIR/slides.md"
CSS_FILE="css/carbon-theme.css"

# Extract presentation name from directory path
PRESENTATION_NAME=$(basename "$PRESENTATION_DIR")
OUTPUT_FILE="$PRESENTATION_DIR/${PRESENTATION_NAME}-standalone.html"

# Colors for output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
RED='\033[0;31m'
NC='\033[0m' # No Color

echo -e "${BLUE}🚀 Building standalone presentation...${NC}"
echo -e "${BLUE}📁 Presentation: $PRESENTATION_DIR${NC}"

# Check if required files exist
if [ ! -f "$INDEX_FILE" ]; then
    echo -e "${RED}❌ Error: $INDEX_FILE not found${NC}"
    exit 1
fi

if [ ! -f "$SLIDES_FILE" ]; then
    echo -e "${RED}❌ Error: $SLIDES_FILE not found${NC}"
    exit 1
fi

if [ ! -f "$CSS_FILE" ]; then
    echo -e "${RED}⚠️  Warning: $CSS_FILE not found${NC}"
fi

# Create temporary file
TEMP_FILE=$(mktemp)

echo -e "${BLUE}📝 Processing files...${NC}"

# Start building the HTML
cat > "$TEMP_FILE" << 'EOF'
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Reveal.js Presentation - Standalone</title>
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/reveal.js@5.0.4/dist/reset.css">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/reveal.js@5.0.4/dist/reveal.css">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/reveal.js@5.0.4/dist/theme/black.css">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/reveal.js@5.0.4/plugin/highlight/monokai.css">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/reveal.js-menu@2.1.0/menu.css">
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=IBM+Plex+Sans:wght@300;400;500;600;700&family=IBM+Plex+Mono:wght@400;500;600&display=swap" rel="stylesheet">
    <style>
EOF

# Add CSS from carbon-theme.css if it exists
if [ -f "$CSS_FILE" ]; then
    echo -e "${BLUE}📦 Embedding CSS from $CSS_FILE...${NC}"
    cat "$CSS_FILE" >> "$TEMP_FILE"
fi

cat >> "$TEMP_FILE" << 'EOF'
    </style>
</head>
<body>
    <div class="reveal">
        <!-- IBM Logo -->
        <div class="ibm-logo">
            <img src="data:image/png;base64,PLACEHOLDER_FOR_IBM_LOGO" alt="IBM Logo">
        </div>
        
        <div class="slides">
EOF

# Convert Markdown to HTML sections
echo -e "${BLUE}🔄 Converting Markdown slides to HTML...${NC}"

# Process slides.md with improved AWK script
awk '
BEGIN {
    in_code = 0
    in_section = 0
    in_list = 0
    vertical = 0
    first_content = 1
}

# Open first section when we encounter first content
first_content && NF > 0 && !/^---$/ && !/^--$/ {
    print "            <section>"
    in_section = 1
    first_content = 0
}

# Handle horizontal slide separator (---)
/^---$/ {
    if (in_list) {
        print "                </ul>"
        in_list = 0
    }
    if (in_section) {
        if (vertical) {
            print "                </section>"
            vertical = 0
        }
        print "            </section>"
    }
    print "            <section>"
    in_section = 1
    first_content = 0
    next
}

# Handle vertical slide separator (--)
/^--$/ {
    if (in_list) {
        print "                </ul>"
        in_list = 0
    }
    if (!vertical) {
        print "                <section>"
        vertical = 1
    } else {
        print "                </section>"
        print "                <section>"
    }
    next
}

# Handle code blocks
/^```/ {
    if (in_list) {
        print "                </ul>"
        in_list = 0
    }
    if (!in_code) {
        lang = substr($0, 4)
        if (lang == "") lang = "plaintext"
        printf "                <pre><code class=\"language-%s\" data-trim data-line-numbers>\n", lang
        in_code = 1
    } else {
        print "                </code></pre>"
        in_code = 0
    }
    next
}

# Handle content inside code blocks
in_code {
    print
    next
}

# Handle images
/^!\[.*\]\(.*\)$/ {
    if (in_list) {
        print "                </ul>"
        in_list = 0
    }
    # Extract alt text and src using gsub (more portable than match with array)
    line = $0
    gsub(/^!\[/, "", line)
    alt = line
    gsub(/\]\(.*$/, "", alt)
    src = $0
    gsub(/^!\[.*\]\(/, "", src)
    gsub(/\)$/, "", src)
    printf "                <img src=\"%s\" alt=\"%s\" style=\"max-height: 500px;\">\n", src, alt
    next
}

# Handle headings
/^# / {
    if (in_list) {
        print "                </ul>"
        in_list = 0
    }
    content = substr($0, 3)
    # Convert markdown formatting
    gsub(/\*\*([^*]+)\*\*/, "<strong>\\1</strong>", content)
    gsub(/`([^`]+)`/, "<code>\\1</code>", content)
    printf "                <h1>%s</h1>\n", content
    next
}

/^## / {
    if (in_list) {
        print "                </ul>"
        in_list = 0
    }
    content = substr($0, 4)
    gsub(/\*\*([^*]+)\*\*/, "<strong>\\1</strong>", content)
    gsub(/`([^`]+)`/, "<code>\\1</code>", content)
    printf "                <h2>%s</h2>\n", content
    next
}

/^### / {
    if (in_list) {
        print "                </ul>"
        in_list = 0
    }
    content = substr($0, 5)
    gsub(/\*\*([^*]+)\*\*/, "<strong>\\1</strong>", content)
    gsub(/`([^`]+)`/, "<code>\\1</code>", content)
    printf "                <h3>%s</h3>\n", content
    next
}

# Handle list items (including nested)
/^  - / {
    content = substr($0, 5)
    gsub(/\*\*([^*]+)\*\*/, "<strong>\\1</strong>", content)
    gsub(/`([^`]+)`/, "<code>\\1</code>", content)
    if (!in_list) {
        print "                <ul>"
        in_list = 1
    }
    printf "                    <li>%s</li>\n", content
    next
}

/^- / {
    content = substr($0, 3)
    gsub(/\*\*([^*]+)\*\*/, "<strong>\\1</strong>", content)
    gsub(/`([^`]+)`/, "<code>\\1</code>", content)
    if (!in_list) {
        print "                <ul>"
        in_list = 1
    }
    printf "                    <li>%s</li>\n", content
    next
}

# Close list if we hit a non-list line
in_list && !/^- / && !/^  - / && NF > 0 {
    print "                </ul>"
    in_list = 0
}

# Handle paragraphs (non-empty lines that are not headings or lists)
NF > 0 && !/^#/ && !/^-/ && !/^!/ {
    if (in_list) {
        print "                </ul>"
        in_list = 0
    }
    content = $0
    # Convert markdown formatting
    gsub(/\*\*([^*]+)\*\*/, "<strong>\\1</strong>", content)
    gsub(/`([^`]+)`/, "<code>\\1</code>", content)
    # Convert links
    gsub(/\[([^\]]+)\]\(([^\)]+)\)/, "<a href=\"\\2\">\\1</a>", content)
    printf "                <p>%s</p>\n", content
    next
}

# Handle empty lines
NF == 0 {
    if (in_list) {
        print "                </ul>"
        in_list = 0
    }
    next
}

END {
    if (in_list) {
        print "                </ul>"
    }
    if (vertical) {
        print "                </section>"
    }
    if (in_section) {
        print "            </section>"
    }
}
' "$SLIDES_FILE" >> "$TEMP_FILE"

# Close the HTML structure with footer
cat >> "$TEMP_FILE" << 'EOF'
        </div>
        
        <!-- Footer -->
        <div class="footer">
            <span class="footer-left">Authored in Markdown, Build by RevealJS, Served from GitHub</span>
            <span class="footer-center">&copy; IBM Corporation 2026</span>
            <span class="footer-right">with help from IBM Bob</span>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/reveal.js@5.0.4/dist/reveal.js"></script>
    <script src="https://cdn.jsdelivr.net/npm/reveal.js@5.0.4/plugin/notes/notes.js"></script>
    <script src="https://cdn.jsdelivr.net/npm/reveal.js@5.0.4/plugin/markdown/markdown.js"></script>
    <script src="https://cdn.jsdelivr.net/npm/reveal.js@5.0.4/plugin/highlight/highlight.js"></script>
    <script src="https://cdn.jsdelivr.net/npm/reveal.js@5.0.4/plugin/zoom/zoom.js"></script>
    <script src="https://cdn.jsdelivr.net/npm/reveal.js@5.0.4/plugin/math/math.js"></script>
    <script src="https://cdn.jsdelivr.net/npm/reveal.js-menu@2.1.0/menu.js"></script>
    <script>
        Reveal.initialize({
            hash: true,
            controls: true,
            progress: true,
            center: false,
            transition: 'fade',
            slideNumber: true,
            
            // PDF export configuration
            pdfMaxPagesPerSlide: 1,
            pdfSeparateFragments: false,
            
            menu: {
                side: 'left',
                width: 'normal',
                numbers: 'all',
                titleSelector: 'h1, h2, h3, h4, h5, h6',
                useTextContentForMissingTitles: false,
                hideMissingTitles: false,
                markers: true,
                custom: false,
                themes: false,
                themesPath: 'dist/theme/',
                transitions: false,
                openButton: true,
                openSlideNumber: true,
                keyboard: true,
                sticky: false,
                autoOpen: true,
                delayInit: false,
                openOnInit: false,
                loadIcons: true
            },
            
            plugins: [ RevealMarkdown, RevealHighlight, RevealNotes, RevealZoom, RevealMath.KaTeX, RevealMenu ]
        });
    </script>
</body>
</html>
EOF

# Embed IBM logo as base64 if it exists
if [ -f "images/IBM_logo®_pos_blue60_RGB.png" ]; then
    echo -e "${BLUE}🖼️  Embedding IBM logo...${NC}"
    IBM_LOGO_BASE64=$(base64 -i "images/IBM_logo®_pos_blue60_RGB.png" | tr -d '\n')
    sed -i.bak "s|PLACEHOLDER_FOR_IBM_LOGO|$IBM_LOGO_BASE64|g" "$TEMP_FILE"
    rm "${TEMP_FILE}.bak" 2>/dev/null || true
fi

# Move temp file to output
mv "$TEMP_FILE" "$OUTPUT_FILE"

echo -e "${GREEN}✅ Success! Created $OUTPUT_FILE${NC}"
echo -e "${BLUE}📊 File size: $(du -h "$OUTPUT_FILE" | cut -f1)${NC}"
echo -e "${BLUE}🌐 Open in browser: file://$(pwd)/$OUTPUT_FILE${NC}"

# Made with Bob