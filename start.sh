#!/bin/bash
node /home/runner/workspace/backend/server.js &
cd /home/runner/workspace/frontend && npm run dev
