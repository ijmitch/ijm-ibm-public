# Modernizing CICS Presentation

A presentation about what it means to modernize CICS, covering tools, software assets, practices, and culture.

## 🚀 View the Presentation

- **Live**: [View Presentation](index.html)
- **Standalone**: [modernizing-cics-standalone.html](modernizing-cics-standalone.html)

## 📦 Contents

- **index.html** - Main presentation file (loads slides from Markdown)
- **slides.md** - Markdown file containing presentation content
- **images/** - Presentation-specific images (bob-1.jpg, bob-2.jpg, devops-guide.jpg, software-mod.jpg)
- **modernizing-cics-standalone.html** - Standalone version
- **PDF**: Modernizing-CICS-What-does-it-mean.pdf

**Common Assets** (in repository root):
- **css/carbon-theme.css** - IBM Carbon Design System theme
- **images/IBM_logo®_pos_blue60_RGB.png** - IBM logo
- **serve-live.py** - Development server with live reload
- **build-standalone.sh** - Script to build standalone HTML version

## 🛠️ Development

### Local Development with Live Reload

```bash
# From repository root
python3 serve-live.py

# Or from this directory
python3 ../../serve-live.py
```

Then open http://localhost:8080/ in your browser. The page will automatically reload when you edit files.

### Build Standalone Version

```bash
# From repository root
./build-standalone.sh presentations/modernizing-cics
```

This creates `modernizing-cics-standalone.html` with all content embedded.

## ✏️ Editing

Edit `slides.md` to modify the presentation content. The Markdown syntax:

- `---` creates a new horizontal slide
- `--` creates a new vertical slide
- `# Title` creates headings
- `![alt](images/image.jpg)` embeds images from the images folder
- `![alt](../../images/image.jpg)` embeds common images

## 🎨 Features

- IBM Carbon Design System theme
- Navigation with arrow keys
- Overview mode (press `Esc`)
- Speaker notes (press `S`)
- Fullscreen mode (press `F`)
- Menu plugin for easy navigation

## 📄 PDF Export

Add `?print-pdf` to the URL and use Chrome's print dialog to save as PDF.

---

**Author**: Ian J Mitchell, IBM Hursley  
**Built with**: Reveal.js