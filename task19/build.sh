#!/bin/sh
# собирать на своей машине
set -e
cd "$(dirname "$0")"
PATH="$HOME/.cargo/bin:$PATH"
cargo build --release --bin sgemm
