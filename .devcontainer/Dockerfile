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

FROM base as project

USER ${USERNAME}
