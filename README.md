# Ian's Presentations

A collection of beautiful presentations built with [Reveal.js](https://revealjs.com/) and hosted on GitHub Pages.

## 🚀 View the Presentations

Once deployed, your presentations will be available at:
```
https://ijmitch.github.io/ijm-ibm-public/
```

## 📁 Repository Structure

```
ijm-ibm-public/
├── css/
│   └── carbon-theme.css         # Common Carbon theme
├── images/
│   └── IBM_logo®_pos_blue60_RGB.png  # Common IBM logo
├── serve-live.py                # Dev server (run from any dir)
├── build-standalone.sh          # Build script for standalone HTML
├── index.html                   # Landing page listing all presentations
├── presentations/               # All presentations go here
│   └── modernizing-cics/       # Example presentation
│       ├── images/             # Presentation-specific images
│       ├── index.html          # Presentation HTML
│       ├── slides.md           # Markdown slides
│       ├── README.md           # Presentation docs
│       └── modernizing-cics-standalone.html
├── .nojekyll                   # GitHub Pages config
└── README.md                   # This file
```

## 📦 Current Presentations

1. **Modernizing CICS** - What do we mean by "Modernizing CICS"?
   - [View Online](presentations/modernizing-cics/index.html)
   - [Standalone Version](presentations/modernizing-cics/modernizing-cics-standalone.html)

## ➕ Adding a New Presentation

### 1. Create a New Presentation Folder

```bash
mkdir -p presentations/my-new-presentation
cd presentations/my-new-presentation
```

### 2. Copy Template Files

Copy the essential files from an existing presentation:

```bash
# From the repository root
cp presentations/modernizing-cics/index.html presentations/my-new-presentation/
cp presentations/modernizing-cics/slides.md presentations/my-new-presentation/
cp presentations/modernizing-cics/README.md presentations/my-new-presentation/
```

Note: Common assets (CSS, images, scripts) are now in the root directories and shared across all presentations.

### 3. Edit Your Slides

Edit `slides.md` in your new presentation folder:

```markdown
# My Presentation Title

## Subtitle

---

## Slide 2

Content here

---

## Slide 3

More content
```

### 4. Add to Landing Page

Edit the root `index.html` and add a new card for your presentation:

```html
<div class="presentation-card">
    <h2>My New Presentation</h2>
    <p>Description of your presentation</p>
    <div class="links">
        <a href="presentations/my-new-presentation/index.html">View Presentation</a>
        <a href="presentations/my-new-presentation/my-new-presentation-standalone.html" class="secondary">Standalone</a>
    </div>
</div>
```

### 5. Test Locally

```bash
# From repository root
python3 serve-live.py

# Or from presentation directory
cd presentations/my-new-presentation
python3 ../../serve-live.py
```

Open http://localhost:8080/ in your browser.

## 🛠️ Setup Instructions for GitHub Pages

### 1. Push to GitHub

```bash
git init
git add .
git commit -m "Initial commit: Multiple Reveal.js presentations"
git branch -M main
git remote add origin https://github.com/ijmitch/ijm-ibm-public.git
git push -u origin main
```

### 2. Enable GitHub Pages

1. Go to your repository on GitHub
2. Click on **Settings**
3. Scroll down to **Pages** in the left sidebar
4. Under **Source**, select **main** branch
5. Click **Save**
6. Wait a few minutes for deployment

Your presentations will be live at `https://ijmitch.github.io/ijm-ibm-public/`

## ✏️ Customizing Presentations

### Markdown Slide Syntax

```markdown
# Slide Title

Content goes here

---

## Next Slide (Horizontal)

More content

--

### Nested Slide (Vertical)

Use -- for vertical slides
```

**Special Markdown Features:**
- Add slide attributes: `<!-- .slide: data-background="#ff0000" -->`
- Add element classes: `Text here <!-- .element: class="fragment" -->`
- Speaker notes: Start a line with `Note:` (won't appear in presentation)

### Change Theme

Replace the theme CSS link in `index.html`:
```html
<link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/reveal.js@5.0.4/dist/theme/black.css">
```

Available themes: black, white, league, beige, sky, night, serif, simple, solarized, blood, moon

### Add Images

Place images in your presentation folder and reference them:
```markdown
![Description](./image.jpg)
```

## 🎨 Features

- **Navigation**: Arrow keys, space bar, or on-screen controls
- **Overview Mode**: Press `Esc` to see all slides
- **Speaker Notes**: Press `S` to open speaker view
- **Fullscreen**: Press `F` for fullscreen mode
- **Menu**: Click the menu icon for navigation
- **Fragments**: Incremental content reveal
- **Code Highlighting**: Syntax highlighting for code blocks
- **Responsive**: Works on mobile and desktop

## 📄 PDF Export

### Method 1: Using Chrome/Chromium Browser

1. Open your presentation in Chrome
2. Add `?print-pdf` to the URL
3. Open Print dialog (Ctrl+P / Cmd+P)
4. Set:
   - **Destination**: Save as PDF
   - **Layout**: Landscape
   - **Margins**: None
   - **Background graphics**: Enabled
5. Click **Save**

### Method 2: Using decktape (Command Line)

```bash
# Install decktape
npm install -g decktape

# Generate PDF
decktape reveal http://localhost:8000/presentations/my-presentation/ presentation.pdf
```

## 🔧 Development Tools

### Live Reload Server

Use the common `serve-live.py` from the root:

```bash
# From repository root
python3 serve-live.py

# Or from any directory
cd presentations/your-presentation
python3 ../../serve-live.py
```

Features:
- Auto-reload on file changes
- Watches .html, .md, .css, .js files
- Runs on http://localhost:8080/

### Build Standalone HTML

Use the common `build-standalone.sh` from the root:

```bash
# From repository root
./build-standalone.sh presentations/your-presentation
```

Creates a single HTML file named `{presentation-name}-standalone.html` with all content embedded (except external CDN resources).

## 📚 Resources

- [Reveal.js Documentation](https://revealjs.com/)
- [Reveal.js GitHub](https://github.com/hakimel/reveal.js)
- [GitHub Pages Documentation](https://docs.github.com/en/pages)
- [Markdown Guide](https://www.markdownguide.org/)

## 🎯 Tips

- Use `data-background` attribute to change slide backgrounds
- Add `class="fragment"` to elements for incremental reveals
- Use `data-transition` to customize slide transitions
- Keep presentations in separate folders for better organization
- Use descriptive folder names (lowercase with hyphens)
- Include a README.md in each presentation folder

## 📝 License

This project uses Reveal.js which is licensed under the MIT license.

---

**Happy Presenting! 🎉**

Built with ❤️ by Ian Mitchell with help from Bob