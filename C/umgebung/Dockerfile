# Kestra mit HyperFrames-CLI, Headless-Chrome und FFmpeg in einem Container.
# Kestra ruft HyperFrames über den Process-Task-Runner direkt auf, ohne Docker-Socket.
# Bauweg nach dem HyperFrames-eigenen Dockerfile.render (v0.9.86), angepasst an die
# Ubuntu-24.04-Basis des Kestra-Images. Baut für arm64 und amd64 (BuildKit setzt TARGETARCH).

# Kestra v2.0.15-slim (Release vom 3.12.2026), per Index-Digest für arm64 und amd64 festgelegt.
FROM kestra/kestra@sha256:6855667f6b14ec6cff27adc0f1fa5384e160873cd81ae5cd2bc1ee1944fd7c2b

USER root
ARG TARGETARCH

# Node.js 22 LTS (Jod), Release 2026-11-11, Prüfsummen aus nodejs.org/dist/v22.23.5/SHASUMS256.txt
ARG NODE_VERSION=22.23.5
ARG NODE_SHA256_ARM64=2babb9eb5264860d540849f4b064a6fbdebcdc323657d9d382ce23d313fd5e09
ARG NODE_SHA256_AMD64=cdeb8670a0c81f51b4dc4ac61919f9b1ad917b304bf8221eb939570663d240f8
# Statisches FFmpeg 8.0.1, dieselbe Build-ID wie im HyperFrames-Dockerfile.render,
# Prüfsummen aus checksums.sha256 des BtbN-Releases
ARG FFMPEG_RELEASE=https://github.com/BtbN/FFmpeg-Builds/releases/download/autobuild-2026-02-28-12-59
ARG FFMPEG_BUILD=ffmpeg-n8.0.1-66-g27b8d1a017
ARG FFMPEG_SHA256_ARM64=d72cc324cb65dd92a9ffe699cc95ccbacfef4def8d3ad9fe2b5164a6a71b9595
ARG FFMPEG_SHA256_AMD64=26d2ecd0cefba99f9d1ea92252a3a4f743a58df4c1c3cf9f8bbaaa40b1fca5b0

RUN case "$TARGETARCH" in \
      arm64) node_arch=arm64; node_sha="$NODE_SHA256_ARM64"; ffmpeg_arch=linuxarm64; ffmpeg_sha="$FFMPEG_SHA256_ARM64" ;; \
      amd64) node_arch=x64;   node_sha="$NODE_SHA256_AMD64"; ffmpeg_arch=linux64;    ffmpeg_sha="$FFMPEG_SHA256_AMD64" ;; \
      *) echo "Nicht unterstützte Architektur: '$TARGETARCH' (BuildKit nötig, arm64 oder amd64)" >&2; exit 1 ;; \
    esac \
    && apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates curl xz-utils \
       fontconfig fonts-liberation fonts-dejavu-core fonts-noto-core \
    && curl -fsSL -o /tmp/node.tar.xz "https://nodejs.org/dist/v${NODE_VERSION}/node-v${NODE_VERSION}-linux-${node_arch}.tar.xz" \
    && echo "${node_sha}  /tmp/node.tar.xz" | sha256sum -c - \
    && tar -xJf /tmp/node.tar.xz -C /usr/local --strip-components=1 --no-same-owner \
       --exclude='*/CHANGELOG.md' --exclude='*/README.md' --exclude='*/LICENSE' --exclude='*/include' \
    && curl -fsSL -o /tmp/ffmpeg.tar.xz "${FFMPEG_RELEASE}/${FFMPEG_BUILD}-${ffmpeg_arch}-gpl-8.0.tar.xz" \
    && echo "${ffmpeg_sha}  /tmp/ffmpeg.tar.xz" | sha256sum -c - \
    && tar -xJf /tmp/ffmpeg.tar.xz -C /usr/local/bin --strip-components=2 --wildcards '*/bin/ffmpeg' '*/bin/ffprobe' \
    && rm -f /tmp/node.tar.xz /tmp/ffmpeg.tar.xz \
    && node --version && ffmpeg -version | head -1

# HyperFrames 0.9.86 und playwright-core 1.61.1 exakt aus dem Lockfile, ohne Lifecycle-Skripte.
WORKDIR /opt/hyperframes
COPY hyperframes/package.json hyperframes/package-lock.json hyperframes/.npmrc ./
RUN npm ci --ignore-scripts --no-audit --no-fund \
    && ln -s /opt/hyperframes/node_modules/.bin/hyperframes /usr/local/bin/hyperframes

# Playwright liefert einen festgelegten chrome-headless-shell: auf amd64 aus Chrome for Testing
# (Datei chrome-headless-shell), auf arm64 als eigenen Build (Datei headless_shell), weil
# Chrome for Testing keinen linux-arm64-Build hat. install-deps zieht die Bibliotheken für Ubuntu 24.04.
ENV PLAYWRIGHT_BROWSERS_PATH=/opt/ms-playwright
RUN node node_modules/playwright-core/cli.js install-deps chromium-headless-shell \
    && node node_modules/playwright-core/cli.js install chromium-headless-shell \
    && rm -rf /var/lib/apt/lists/* \
    && SHELL_PATH=$(find /opt/ms-playwright -type f \( -name headless_shell -o -name chrome-headless-shell \) | head -1) \
    && test -x "$SHELL_PATH" \
    && ln -s "$SHELL_PATH" /usr/local/bin/chrome-headless-shell \
    && fc-cache -f

# Keine Telemetrie, keine Selbstaktualisierung, keine Nachinstallation zur Laufzeit.
ENV HYPERFRAMES_NO_TELEMETRY=1 \
    DO_NOT_TRACK=1 \
    HYPERFRAMES_NO_UPDATE_CHECK=1 \
    HYPERFRAMES_NO_AUTO_INSTALL=1 \
    HYPERFRAMES_NO_OPTIONAL_INSTALL=1 \
    HYPERFRAMES_SKIP_SKILLS=1 \
    HYPERFRAMES_CHROME_SANDBOX=0 \
    HYPERFRAMES_BROWSER_PATH=/usr/local/bin/chrome-headless-shell \
    PRODUCER_HEADLESS_SHELL_PATH=/usr/local/bin/chrome-headless-shell \
    PUPPETEER_SKIP_CHROMIUM_DOWNLOAD=true \
    PUPPETEER_EXECUTABLE_PATH=/usr/local/bin/chrome-headless-shell \
    PRODUCER_RESTRICT_PAGE_NETWORK=true \
    CONTAINER=true

WORKDIR /app
USER kestra
