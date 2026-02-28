FROM ubuntu:24.04

# ── Versions ─────────────────────────────────────────────────────────────────
ENV LIBWEBSOCKET_VERSION=4.3.7
ENV SRTP_VERSION=2.7.0
ENV LIBNICE_VERSION=0.1.23
ENV LIBMICROHTTPD_VERSION=v0.9.77
ENV LUA_VERSION=5.4.8
ENV DUKTAPE_VERSION=2.7.0
ENV JANUS_VERSION=v1.4.0

ENV DEBIAN_FRONTEND=noninteractive
ENV TZ=UTC

# Update package manager and install base packages
RUN apt-get update && apt-get install -y \
    ca-certificates \
    apt-transport-https \
    software-properties-common \
    && rm -rf /var/lib/apt/lists/*

# Install development dependencies
RUN apt-get update && apt-get install -y \
    # Build tools
    build-essential \
    cmake \
    make \
    gcc \
    g++ \
    libc6-dev \
    autotools-dev \
    automake \
    autopoint \
    libtool \
    pkg-config \
    gengetopt \
    git \
    unzip \
    zip \
    # Core library dependencies
    libjansson-dev \
    libnice-dev \
    libssl-dev \
    libsofia-sip-ua-dev \
    libglib2.0-dev \
    zlib1g-dev \
    # Audio processing
    libopus-dev \
    libspeexdsp-dev \
    libogg-dev \
    # Network and config libraries
    libcurl4-openssl-dev \
    libini-config-dev \
    libcollection-dev \
    libconfig-dev \
    # System tools
    wget \
    curl \
    vim \
    sudo \
    rsync \
    cron \
    lsof \
    plocate \
    dnsutils \
    tcpdump \
    # Services
    mysql-client \
    #openssh-server \
    supervisor \
    certbot \
    # Multimedia
    mplayer \
    gstreamer1.0-tools \
    # Debugging
    gdb \
    && rm -rf /var/lib/apt/lists/* \
    && apt-get clean

# libwebsockets
RUN cd /tmp/ && wget https://github.com/warmcat/libwebsockets/archive/v${LIBWEBSOCKET_VERSION}.tar.gz && \
    tar xzvf v${LIBWEBSOCKET_VERSION}.tar.gz && \
    cd libwebsockets-${LIBWEBSOCKET_VERSION} && \
    mkdir build && \
    cd build && \
    cmake -DCMAKE_INSTALL_PREFIX:PATH=/usr -DCMAKE_C_FLAGS="-fpic" -DLWS_MAX_SMP=1 -DLWS_IPV6="ON" .. && \
    make && make install

# libsrtp
RUN cd /tmp/ && wget https://github.com/cisco/libsrtp/archive/v${SRTP_VERSION}.tar.gz && \
    tar xfv v${SRTP_VERSION}.tar.gz && \
    cd libsrtp-${SRTP_VERSION} && \
    ./configure --prefix=/usr --enable-openssl && \
    make shared_library && sudo make install

# libnice
RUN cd / && apt-get remove -y libnice-dev libnice10 && apt-get update -y && apt-get install -y meson ninja-build && \
    git clone https://gitlab.freedesktop.org/libnice/libnice.git && \
    cd libnice && \
    git checkout ${LIBNICE_VERSION} && \
    meson --prefix=/usr build && \
    ninja -C build && \
    sudo ninja -C build install

# usrsctp (DataChannels)
RUN cd / && git clone https://github.com/sctplab/usrsctp && \
    cd usrsctp && \
    ./bootstrap && \
    ./configure --prefix=/usr --disable-programs --disable-inet --disable-inet6 && \
    make && sudo make install

# libmicrohttpd
RUN apt-get update && apt-get install -y autoconf texinfo automake && \
    cd /tmp && git clone https://git.gnunet.org/libmicrohttpd.git && \
    cd libmicrohttpd && git checkout ${LIBMICROHTTPD_VERSION} && autoreconf -fi && \
    ./configure --prefix=/usr --enable-messages --enable-https && make && make install

# Lua (for plugin scripting)
RUN curl -L -R -O https://www.lua.org/ftp/lua-${LUA_VERSION}.tar.gz \
    && tar zxf lua-${LUA_VERSION}.tar.gz \
    && cd lua-${LUA_VERSION} \
    && make all test \
    && make install \
    && lua -v

# Duktape (for JavaScript plugin scripting)
RUN cd /tmp/ && curl -R -O https://duktape.org/duktape-${DUKTAPE_VERSION}.tar.xz \
    && tar xf duktape-${DUKTAPE_VERSION}.tar.xz \
    && mv duktape-${DUKTAPE_VERSION} / && cd /duktape-${DUKTAPE_VERSION} \
    && make -f Makefile.cmdline \
    && ln -s /duktape-${DUKTAPE_VERSION}/duk /usr/local/bin/duk \
    && duk

# FFmpeg and AV libraries (for post-processing)
RUN apt-get update -y && apt-get install -y \
    libavutil58 libavcodec60 libavformat60 \
    libavutil-dev libavcodec-dev libavformat-dev \
    ffmpeg \
    && rm -rf /var/lib/apt/lists/*

# Janus Gateway
RUN cd / && git clone https://github.com/meetecho/janus-gateway.git && cd /janus-gateway && \
    git checkout refs/tags/${JANUS_VERSION} && \
    sh autogen.sh && \
    ./configure --prefix=/usr/local \
    --enable-post-processing \
    --disable-rabbitmq \
    --disable-mqtt \
    --disable-unix-sockets \
    --enable-all-handlers && \
    make && make install && make configs

# Nginx
RUN apt-get update -y && apt-get install -y nginx && rm -rf /var/lib/apt/lists/*
COPY nginx.conf /etc/nginx/nginx.conf

RUN apt-get clean && \
    rm -rf /var/lib/apt/lists/*

SHELL ["/bin/bash", "-l", "-euxo", "pipefail", "-c"]

CMD nginx && janus
