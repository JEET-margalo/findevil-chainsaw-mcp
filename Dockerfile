# SANS Find Evil! Hackathon - Chainsaw MCP Integration
# Dockerized Demo Environment

FROM ubuntu:22.04

# Avoid prompts
ENV DEBIAN_FRONTEND=noninteractive

# Install core dependencies
RUN apt-get update && apt-get install -y \
    python3 \
    python3-pip \
    python3-venv \
    git \
    curl \
    wget \
    unzip \
    sudo \
    && rm -rf /var/lib/apt/lists/*

# Install Chainsaw (v2.10.0)
RUN wget https://github.com/WithSecureLabs/chainsaw/releases/download/v2.10.0/chainsaw_x86_64-unknown-linux-gnu.tar.gz && \
    tar -xvf chainsaw_x86_64-unknown-linux-gnu.tar.gz && \
    mv chainsaw /usr/local/bin/ && \
    rm chainsaw_x86_64-unknown-linux-gnu.tar.gz

# Install Sigma Rules
RUN git clone --depth=1 https://github.com/SigmaHQ/sigma.git /opt/sigma

# Create workspace
WORKDIR /app

# Copy the Protocol SIFT / Valhuntir packages
COPY sift-mcp /app/sift-mcp

# Install Valhuntir stack
RUN pip3 install --upgrade pip && \
    pip3 install -e /app/sift-mcp/packages/sift-common && \
    pip3 install -e /app/sift-mcp/packages/forensic-knowledge && \
    pip3 install -e /app/sift-mcp/packages/sift-mcp

# Set environment variables for the MCP server
ENV SIFT_CATALOG_DIR=/app/sift-mcp/packages/sift-mcp/data/catalog
ENV PYTHONPATH=/app/sift-mcp/packages/sift-common/src:/app/sift-mcp/packages/forensic-knowledge/src:/app/sift-mcp/packages/sift-mcp/src

# Default command: Start the sift-mcp server
ENTRYPOINT ["python3", "-m", "sift_mcp.server"]
