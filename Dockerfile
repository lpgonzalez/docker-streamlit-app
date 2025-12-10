# Stage: build wheels / install deps
FROM python:3.12-slim-trixie AS builder

WORKDIR /app

# Install build-time packages needed to build wheels / native deps.
# These will NOT be present in the final runtime images to keep them small.
RUN apt-get update && apt-get install -y \
    curl \
    build-essential \
    && rm -rf /var/lib/apt/lists/*

# Copy requirements and install into a relocatable prefix (/install).
COPY app/requirements.txt /app/requirements.txt
RUN pip install --upgrade pip \
    && pip install --prefix=/install -r requirements.txt


# ----------------------------------------------------
# Stage: production runtime image
# - Minimal runtime image, no build-essential, only required runtime system packages
FROM python:3.12-slim-trixie AS runtime

WORKDIR /app

# Install only required runtime system packages (no build tools)
RUN apt-get update && apt-get install -y \
    curl \
    && rm -rf /var/lib/apt/lists/*

# Copy installed Python packages and app source from builder
COPY --from=builder /install /usr/local
COPY app /app

EXPOSE 8501

# Healthcheck for container orchestration (only for runtime)
HEALTHCHECK CMD curl --fail http://localhost:8501/_stcore/health

# Production entrypoint
ENTRYPOINT ["streamlit", "run", "myst_v4.py", "--server.port=8501", "--server.address=0.0.0.0"]
