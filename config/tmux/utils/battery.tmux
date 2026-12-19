#!/bin/env sh
echo "$(scripter battery status | jq -r '.capacity')% "
