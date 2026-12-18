import http.server
import socketserver
import os
import sys

PORT = 9999
DIRECTORY = r"C:\Users\hugot\OneDrive\Documentos\ANTIGRAVITY\WEB_MINIDRAMAS_REFACTOR"

os.chdir(DIRECTORY)

Handler = http.server.SimpleHTTPRequestHandler

class MyHandler(Handler):
    def end_headers(self):
        self.send_header('Cache-Control', 'no-cache, no-store, must-revalidate')
        self.send_header('Pragma', 'no-cache')
        self.send_header('Expires', '0')
        super().end_headers()

with socketserver.TCPServer(("", PORT), MyHandler) as httpd:
    print(f"Servidor iniciado en http://127.0.0.1:{PORT}")
    print(f"Sirviendo archivos desde: {DIRECTORY}")
    print(f"Abre en tu navegador: http://127.0.0.1:{PORT}/index.html")
    print("Presiona Ctrl+C para detener")
    httpd.serve_forever()
