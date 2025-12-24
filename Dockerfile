FROM ubuntu:latest

# Prevent interactive prompts during package installation
ENV DEBIAN_FRONTEND=noninteractive

# Install system dependencies
RUN apt-get update && apt-get install -y \
    # WebKitGTK runtime and driver
    webkit2gtk-driver \
    # For headless testing
    xvfb \
    # wpt dependencies
    git \
    python3 \
    python3-pip \
    python3-venv \
    # Build tools for custom WebKitGTK builds
    cmake \
    ninja-build \
    gcc \
    g++ \
    pkg-config \
    # Additional utilities
    curl \
    ca-certificates \
    && rm -rf /var/lib/apt/lists/*

# Set up working directory
WORKDIR /wpt

# Clone web-platform-tests repository
RUN git clone --depth 1 https://github.com/web-platform-tests/wpt.git .

# Install wpt Python dependencies
RUN python3 -m pip install --break-system-packages -r requirements.txt

# Now set up hosts file
RUN ./wpt make-hosts-file | tee -a /etc/hosts

# Environment variables
ENV WPT_BROWSER=webkitgtk_minibrowser
ENV DISPLAY=:99

# Create entrypoint script
RUN echo '#!/bin/bash\n\
set -e\n\
\n\
# Start Xvfb in background for headless mode\n\
Xvfb :99 -screen 0 1280x1024x24 &\n\
XVFB_PID=$!\n\
\n\
# Wait for Xvfb to be ready\n\
sleep 2\n\
\n\
# Trap to cleanup Xvfb on exit\n\
trap "kill $XVFB_PID 2>/dev/null || true" EXIT\n\
\n\
# Run wpt with provided arguments\n\
exec ./wpt run --log-mach=- "$@" webkitgtk_minibrowser\n\
' > /entrypoint.sh && chmod +x /entrypoint.sh

ENTRYPOINT ["/entrypoint.sh"]

# Default: run all tests (can be overridden)
CMD []
