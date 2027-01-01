FROM ubuntu:resolute AS base

# Prevent Ubuntu from deleting downloaded packages automatically
RUN rm -f /etc/apt/apt.conf.d/docker-clean; \
  echo 'Binary::apt::APT::Keep-Downloaded-Packages "true";' > /etc/apt/apt.conf.d/keep-cache

# root password is `root`
RUN echo 'root:root' | chpasswd

ENV DEBIAN_FRONTEND=noninteractive

RUN --mount=type=cache,target=/var/cache/apt,sharing=locked \
  --mount=type=cache,target=/var/lib/apt/lists,sharing=locked \
  apt-get update && \
  apt-get install -y --no-install-recommends \
  git \
  curl \
  sudo \
  tmux \
  procps \
  xz-utils \
  openssh-client \
  ca-certificates \
  build-essential && \
  rm -rf /var/lib/apt/lists/*

# refer to: https://aka.ms/dev-containers-non-root
ARG USERNAME=ubuntu
ARG USER_UID=1000
ARG USER_GID=${USER_UID}

# change existing user id
RUN groupmod --gid ${USER_GID} ${USERNAME} \
  && usermod --uid ${USER_UID} --gid ${USER_GID} ${USERNAME} \
  && chown -R ${USER_UID}:${USER_GID} /home/${USERNAME}

# add USERNAME to sudoer and no password
RUN echo ${USERNAME} ALL=\(root\) NOPASSWD:ALL > /etc/sudoers.d/${USERNAME} \
  && chmod 0440 /etc/sudoers.d/${USERNAME} \
  && visudo -cf /etc/sudoers.d/${USERNAME}

# install latest uv
COPY --from=ghcr.io/astral-sh/uv:latest /uv /uvx /bin/

# Sets a predictable cache path. Pair this with BuildKit cache mounts (--mount=type=cache,target=/root/.cache/uv) or Docker volumes to reuse downloaded wheels across builds.
ENV UV_CACHE_DIR=/tmp/uv-cache

# Copies files from the cache instead of hardlinking them. Essential when using Docker cache mounts (--mount=type=cache) or external volumes, since hardlinks fail across different filesystems.
ENV UV_LINK_MODE=copy

# Compiles .py files to .pyc during the image build rather than at container runtime. This improves container startup time (at the cost of slightly larger image size).
ENV  UV_COMPILE_BYTECODE=1

# never/0: Prevents uv from downloading standalone Python builds, forcing it to use the base image's system Python. (Use automatic only if your base image lacks Python, such as bare ubuntu or debian images).
ENV UV_PYTHON_DOWNLOADS=automatic

# Tells uv pip commands to install directly into the global system Python without needing the --system flag or a virtual environment.
ENV UV_SYSTEM_PYTHON=0

FROM base AS display

USER root

ARG TARGETARCH
ARG S6_OVERLAY_VERSION=3.2.3.2

RUN --mount=type=cache,target=/var/cache/apt,sharing=locked \
  --mount=type=cache,target=/var/lib/apt/lists,sharing=locked \
  apt-get update && \
  apt-get install -y --no-install-recommends \
  tigervnc-standalone-server \
  tigervnc-tools \
  openbox \
  novnc \
  websockify \
  xauth \
  x11-utils \
  x11-xserver-utils \
  xfonts-base \
  xterm \
  fonts-dejavu-core

# Install s6-overlay.
RUN set -eux; \
  case "$TARGETARCH" in \
  amd64) S6_ARCH=x86_64 ;; \
  arm64) S6_ARCH=aarch64 ;; \
  *) echo "Unsupported architecture: $TARGETARCH"; exit 1 ;; \
  esac; \
  url="https://github.com/just-containers/s6-overlay/releases/download/v${S6_OVERLAY_VERSION}"; \
  cd /tmp; \
  for archive in s6-overlay-noarch.tar.xz s6-overlay-${S6_ARCH}.tar.xz; do \
  curl -fsSLO "$url/$archive"; \
  curl -fsSLO "$url/$archive.sha256"; \
  sha256sum -c "$archive.sha256"; \
  tar -C / -Jxpf "$archive"; \
  rm "$archive" "$archive.sha256"; \
  done

RUN install -d -m 1777 /tmp/.X11-unix

# note: need build from dotfiles root
COPY --chmod=755 docker/s6/s6-rc.d/ /etc/s6-overlay/s6-rc.d/
COPY --chmod=755 docker/s6/user-bundles.d/ /etc/s6-overlay/user-bundles.d/
COPY --chmod=755 docker/s6/vnc-init-service.sh /usr/local/bin/vnc-init-service.sh
COPY --chmod=755 docker/vnc-init.sh /usr/local/bin/vnc-init.sh

ENV DESKTOP_USER=${USERNAME} \
  S6_BEHAVIOUR_IF_STAGE2_FAILS=2 \
  DISPLAY=:1 \
  VNC_GEOMETRY=1280x800 \
  VNC_DEPTH=24

EXPOSE 6080

ENTRYPOINT ["/init"]

FROM display AS project

USER ${USERNAME}
