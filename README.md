# Janus WebRTC Gateway - Docker

Dockerized [Janus WebRTC Gateway](https://github.com/meetecho/janus-gateway) v1.4.0 on Ubuntu 24.04, with all dependencies compiled from source.

## Quick Start

```bash
# Build and start
./start.sh

# Open the Janus demo pages
open http://localhost:8086

# Stop
./stop.sh
```

Or build manually:

```bash
./build.sh          # tags as janus-webrtc-gateway:YYYYMMDD
./build.sh v1.4.0   # tags as janus-webrtc-gateway:v1.4.0
```

## Ports

|Port|Protocol|Service|
|------|----------|---------|
|8086|TCP|Nginx - Janus demo pages|
|8088|TCP|Janus HTTP API|
|8089|TCP|Janus HTTPS API|
|8188|TCP|Janus WebSocket API|
|8989|TCP|Janus Secure WebSocket API|
|7088|TCP|Janus Admin HTTP API|
|7188|TCP|Janus Admin WebSocket API|
|20000-20100|UDP|RTP media|

## Components

|Component|Version|License|Purpose|
|-----------|---------|---------|---------|
|Janus Gateway|1.4.0|GPLv3|WebRTC server|
|libwebsockets|4.3.7|MIT|WebSocket transport|
|libsrtp|2.7.0|BSD-3-Clause|Secure RTP|
|libnice|0.1.23|LGPL-2.1/MPL-1.1|ICE/STUN/TURN|
|usrsctp|latest|BSD-3-Clause|DataChannels|
|libmicrohttpd|0.9.77|LGPL-2.1|HTTP transport|
|Lua|5.4.8|MIT|Plugin scripting|
|Duktape|2.7.0|MIT|JS plugin scripting|
|FFmpeg|system|LGPL-2.1|Post-processing|
|Nginx|system|BSD-2-Clause|Static file server|

## Configuration

Janus config files are at `/usr/local/etc/janus/` inside the container, persisted via a named Docker volume (`janus-config`).

```bash
# Copy default configs to a local directory for editing
docker cp janus-gateway:/usr/local/etc/janus/ ./config/janus/

# Edit ./config/janus/*.jcfg as needed, then copy back
docker cp ./config/janus/. janus-gateway:/usr/local/etc/janus/

# Restart to apply changes
./stop.sh && ./start.sh
```

Key config files:

- `janus.jcfg` - Core settings (STUN/TURN servers, API tokens, logging)
- `janus.transport.http.jcfg` - HTTP/HTTPS API settings
- `janus.transport.websockets.jcfg` - WebSocket settings
- `janus.plugin.videoroom.jcfg` - Video room plugin
- `janus.plugin.audiobridge.jcfg` - Audio bridge plugin

## Janus Build Options

The image builds Janus with:

- `--enable-post-processing` - recording post-processing tools
- `--enable-all-handlers` - all event handlers
- `--disable-rabbitmq` / `--disable-mqtt` / `--disable-unix-sockets` - unused transports removed

## License

MIT

## Notes

This repo is derived from:

- [wangsrGit119/janus-webrtc-gateway-docker](https://github.com/wangsrGit119/janus-webrtc-gateway-docker)
- [canyan/janus-gateway-docker](https://gitlab.com/canyan/janus-gateway-docker)
