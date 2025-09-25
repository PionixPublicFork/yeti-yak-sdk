#!/bin/bash

SCRIPT_DIR="$(dirname "$0")"
cd "$SCRIPT_DIR"
echo "SCRIPT_DIR: $SCRIPT_DIR"

branch=release/kirkstone/fork/2025.4.1
git pull originSeek $branch
git status