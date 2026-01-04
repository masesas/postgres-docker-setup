#!/bin/bash

docker stop postgres16-postgis 2>/dev/null || true
docker rm -f postgres16-postgis 2>/dev/null || true
docker rmi -f postgres16-postgis 2>/dev/null || true