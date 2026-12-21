FROM mcr.microsoft.com/devcontainers/base:ubuntu-24.04

RUN apt-get update \
 && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
      openssh-server openssh-client gnupg file unzip csvkit \
      python3 python3-pandas python3-openpyxl \
 && rm -rf /var/lib/apt/lists/*

COPY assessment/ /usr/local/lib/assessment/
RUN bash /usr/local/lib/assessment/build-setup.sh
