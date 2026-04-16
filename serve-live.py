#!/usr/bin/env python3
"""
Simple HTTP server with live reload for reveal.js presentations.
Uses browser-sync style approach with WebSocket for reliability.
"""

import http.server
import socketserver
import os
import sys
import json
import hashlib
import time
from pathlib import Path
from threading import Thread
from watchdog.observers import Observer
from watchdog.events import FileSystemEventHandler

PORT = 8080
WATCH_EXTENSIONS = {'.html', '.md', '.css', '.js', '.json', '.yaml', '.yml'}

class ChangeDetector(FileSystemEventHandler):
    """Detect file changes and track them"""
    
    def __init__(self):
        self.last_change = time.time()
        self.changed = False
    
    def on_modified(self, event):
        if event.is_directory:
            return
        
        file_path = Path(event.src_path)
        if file_path.suffix in WATCH_EXTENSIONS:
            print(f"📝 Changed: {file_path.name}")
            self.last_change = time.time()
            self.changed = True
    
    def on_created(self, event):
        if event.is_directory:
            return
        
        file_path = Path(event.src_path)
        if file_path.suffix in WATCH_EXTENSIONS:
            print(f"✨ Created: {file_path.name}")
            self.last_change = time.time()
            self.changed = True

class LiveReloadHandler(http.server.SimpleHTTPRequestHandler):
    """HTTP handler with live reload injection"""
    
    change_detector = None
    
    def do_GET(self):
        # API endpoint to check for changes
        if self.path == '/api/check-reload':
            self.send_response(200)
            self.send_header('Content-Type', 'application/json')
            self.send_header('Cache-Control', 'no-cache')
            self.end_headers()
            
            response = {
                'changed': self.change_detector.changed,
                'timestamp': self.change_detector.last_change
            }
            self.change_detector.changed = False
            
            self.wfile.write(json.dumps(response).encode())
            return
        
        # Inject live reload for HTML files
        if self.path.endswith('.html') or self.path == '/':
            try:
                file_path = 'index.html' if self.path == '/' else self.path.lstrip('/')
                
                with open(file_path, 'r', encoding='utf-8') as f:
                    content = f.read()
                
                # Inject live reload script
                reload_script = """
    <script>
        // Live reload - polls for changes
        let lastCheck = Date.now();
        
        function checkForReload() {
            fetch('/api/check-reload')
                .then(res => res.json())
                .then(data => {
                    if (data.changed && data.timestamp > lastCheck) {
                        console.log('🔄 Reloading...');
                        location.reload();
                    }
                    lastCheck = Date.now();
                })
                .catch(err => console.log('Live reload check failed:', err));
        }
        
        // Check every 500ms
        setInterval(checkForReload, 500);
        console.log('✅ Live reload active');
    </script>
</body>"""
                content = content.replace('</body>', reload_script)
                
                self.send_response(200)
                self.send_header('Content-Type', 'text/html; charset=utf-8')
                self.send_header('Content-Length', str(len(content.encode('utf-8'))))
                self.end_headers()
                self.wfile.write(content.encode('utf-8'))
                return
            except FileNotFoundError:
                pass
        
        # Default handling
        return super().do_GET()
    
    def log_message(self, format, *args):
        """Simplified logging"""
        try:
            message = format % args
            if '/api/check-reload' not in message and 'favicon.ico' not in message:
                print(f"🌐 {message}")
        except:
            pass

def main():
    """Start the server"""
    print("=" * 60)
    print("🚀 Reveal.js Live Reload Server")
    print("=" * 60)
    
    # Setup file watcher
    change_detector = ChangeDetector()
    observer = Observer()
    observer.schedule(change_detector, path='.', recursive=True)
    observer.start()
    print("👀 Watching for changes...")
    
    # Share change detector with handler
    LiveReloadHandler.change_detector = change_detector
    
    # Start server
    try:
        socketserver.TCPServer.allow_reuse_address = True
        with socketserver.TCPServer(("", PORT), LiveReloadHandler) as httpd:
            print(f"\n✅ Server: http://localhost:{PORT}/")
            print(f"📂 Directory: {os.getcwd()}")
            print(f"📝 Watching: {', '.join(WATCH_EXTENSIONS)}")
            print("\n💡 Press Ctrl+C to stop\n")
            httpd.serve_forever()
    except KeyboardInterrupt:
        print("\n\n👋 Stopping...")
        observer.stop()
        observer.join()
        print("✅ Stopped")
    except OSError as e:
        if "Address already in use" in str(e):
            print(f"\n❌ Port {PORT} is already in use!")
            print(f"💡 Stop it with: lsof -ti:{PORT} | xargs kill -9")
        else:
            print(f"\n❌ Error: {e}")
        sys.exit(1)

if __name__ == "__main__":
    main()

# Made with Bob
