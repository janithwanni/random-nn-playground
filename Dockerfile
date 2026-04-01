FROM rocker/r-ver:4.4.2
 
# ------------------------------------------------------------
# System dependencies
#   - libcurl / libssl / libxml2  →  common R package deps
#   - curl                        →  uv installer
#   - libpython3-dev / python3    →  native extension fallback
# ------------------------------------------------------------
RUN apt-get update && apt-get install -y --no-install-recommends \
        curl \
        libcurl4-openssl-dev \
        libssl-dev \
        libxml2-dev \
        libfontconfig1-dev \
        libharfbuzz-dev \
        libfribidi-dev \
        libfreetype6-dev \
        libpng-dev \
        libcairo2-dev \
        libtiff5-dev \
        libjpeg-dev \
        python3 \
        python3-dev \
        cargo \
        cmake \
        pandoc \
        rustc \
        xz-utils \
    && rm -rf /var/lib/apt/lists/*

# ------------------------------------------------------------
# Install uv (fast Python package / project manager)
# Installs to /root/.local/bin by default
# ------------------------------------------------------------
RUN curl -LsSf https://astral.sh/uv/install.sh | sh
 
ENV PATH="/root/.local/bin:${PATH}"
 
# Verify uv is callable
RUN uv --version

# ------------------------------------------------------------
# R packages
#   pak   → fast, reliable installer
#   rhino → Shiny application framework (pulls shiny etc.)
# ------------------------------------------------------------
RUN Rscript -e "install.packages('pak')"
RUN Rscript -e "pak::pak('renv')"

# ------------------------------------------------------------
# Application
# ------------------------------------------------------------
WORKDIR /app
 
# Copy project files.
# Adjust the COPY sources to match your repository layout.
COPY . .
 
# If the project uses renv, restore the library:
RUN Rscript -e "renv::restore()"
 
# ------------------------------------------------------------
# uv Python environment
# uv reads pyproject.toml / .python-version from the workdir.
# Running `uv sync` (or `uv run python --version`) here causes
# uv to resolve + cache the virtual-env at build time so the
# first container start is instant.
# ------------------------------------------------------------
RUN uv sync --frozen || uv run python --version

RUN uv pip install torch torchvision torchaudio \
        --index-url https://download.pytorch.org/whl/cpu
 
# ------------------------------------------------------------
# Runtime
# ------------------------------------------------------------
EXPOSE 5789
 
CMD ["R", "-e", "shiny::runApp(appDir = rhino::app(), host='0.0.0.0', port = 5789)"]
