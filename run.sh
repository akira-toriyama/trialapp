#!/bin/zsh
# Build Trialapp.app, stop the running instance and start the new one with
# TRIALAPP_DEBUG on (debug lines in /tmp/trialapp.log).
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
open ./Trialapp.app --env TRIALAPP_DEBUG=1
echo "Trialapp.app launched (TRIALAPP_DEBUG on → /tmp/trialapp.log). Stop: ./stop.sh"
