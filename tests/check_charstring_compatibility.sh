#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
scons dev_build=yes "$@" \
    src/anticheat_client_interface.os \
    src/anticheat_server_interface.os \
    src/eosg_multiplayer_peer.os \
    src/eosg_packet_peer_mediator.os
