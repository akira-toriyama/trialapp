#!/bin/zsh
# Build Myapp.app, stop the running instance and start the new one with
# MYAPP_DEBUG on (debug lines in /tmp/myapp.log).
#
#   ./run.sh
#
# If the app needs a macOS permission, run ./setup-signing-cert.sh once first, so
# that the permission outlives the next build.
set -e
cd "$(dirname "$0")"

./package.sh
./stop.sh
sleep 0.3

# `open` does not pass on the shell's environment.
open ./Myapp.app --env MYAPP_DEBUG=1
echo "Myapp.app launched (MYAPP_DEBUG on → /tmp/myapp.log). Stop: ./stop.sh"
