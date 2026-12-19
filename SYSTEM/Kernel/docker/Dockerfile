FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive
ENV LC_ALL=C

RUN apt-get update && \
    apt-get install -y --no-install-recommends \
        build-essential \
        git \
        bc \
        bison \
        flex \
        libncurses5-dev \
        libncurses5 \
        libtinfo5 \
        libssl-dev \
        libelf-dev \
        python3 \
        perl \
        rsync \
        cpio \
        kmod \
        file \
        wget \
        curl \
        xz-utils \
        unzip \
        u-boot-tools \
        ca-certificates \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /workspace
