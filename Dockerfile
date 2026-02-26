FROM python:3.13-slim

WORKDIR /app

# Copy all files
COPY . /app/

# Install only brotli for compression (optional but recommended)
RUN pip install brotli

# Create the server script
RUN echo 'import os\n\
import sys\n\
import brotli\n\
from http.server import HTTPServer, SimpleHTTPRequestHandler\n\
\n\
# Ensure we serve files from the correct directory\n\
os.chdir("/app")\n\
\n\
class FastDLHandler(SimpleHTTPRequestHandler):\n\
    def end_headers(self):\n\
        # Handle .bz2 requests by serving uncompressed files\n\
        # CS2 requests .bz2 but we have .svg files\n\
        self.send_header("Access-Control-Allow-Origin", "*")\n\
        super().end_headers()\n\
\n\
    def do_GET(self):\n\
        # Rewrite .bz2 requests to .svg\n\
        if self.path.endswith(".svg.bz2"):\n\
            self.path = self.path.replace(".bz2", "")\n\
            print(f"Rewrote request to: {self.path}")\n\
        return super().do_GET()\n\
\n\
if __name__ == "__main__":\n\
    print("Starting FastDL server on port 8000")\n\
    print("Current directory contents:")\n\
    os.system("ls -la")\n\
    print("\\nIcon directory contents:")\n\
    os.system("ls -la panorama/images/icons/skillgroups/ || echo 'No icons found'")\n\
    \n\
    server = HTTPServer(("0.0.0.0", 8000), FastDLHandler)\n\
    print("Server running at http://0.0.0.0:8000")\n\
    server.serve_forever()' > /app/server.py

# Expose the port
EXPOSE 8000

# Run the server
CMD ["python", "/app/server.py"]