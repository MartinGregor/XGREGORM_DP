#!/usr/bin/env bash
# xgregorm: lokalny Overleaf v Docker Desktop (funguje aj bez integracie WSL, cez docker.exe).
# Pouzitie: bash xgregorm_latex_tools/xgregorm_overleaf_docker.sh up|stop|status|logs
# Kontajnery: sharelatex (obraz sharelatex/sharelatex:6.1.2-with-texlive), olmongo (mongo:8.0, replSet overleaf),
# olredis (redis:6.2), siet olnet, data v zvazkoch ol_data, ol_mongo, ol_redis. Web: http://localhost:8080
# Prihlasenie: ~/overleaf/xgregorm_overleaf_prihlasenie.txt (mimo gitu).
set -euo pipefail
if command -v docker >/dev/null; then D=docker; else
  D=/mnt/c/Users/marti/AppData/Local/Programs/DockerDesktop/resources/bin/docker.exe
  export DOCKER_CONFIG='C:\Users\marti\.docker_xg' WSLENV=DOCKER_CONFIG
fi
IMG=sharelatex/sharelatex:6.1.2-with-texlive
case "${1:-status}" in
  up)
    $D network inspect olnet >/dev/null 2>&1 || $D network create olnet >/dev/null
    $D start olredis olmongo >/dev/null 2>&1 || true
    if $D inspect sharelatex >/dev/null 2>&1; then $D start sharelatex >/dev/null; else
      $D run -d --name sharelatex --network olnet --restart unless-stopped -p 127.0.0.1:8080:80 -v ol_data:/var/lib/overleaf \
        -e OVERLEAF_APP_NAME="Overleaf lokalne" -e OVERLEAF_MONGO_URL=mongodb://mongo/sharelatex -e OVERLEAF_REDIS_HOST=redis \
        -e REDIS_HOST=redis -e ENABLED_LINKED_FILE_TYPES=project_file,project_output_file -e ENABLE_CONVERSIONS=true \
        -e EMAIL_CONFIRMATION_DISABLED=true \
        -e OVERLEAF_ALLOW_PUBLIC_ACCESS=true -e OVERLEAF_ALLOW_ANONYMOUS_READ_AND_WRITE_SHARING=true -e OVERLEAF_SITE_URL=http://localhost:8080 $IMG >/dev/null
    fi
    echo "Overleaf: http://localhost:8080 (start trva ~30 s)";;
  stop) $D stop sharelatex olmongo olredis >/dev/null; echo zastavene;;
  logs) $D logs --tail 50 sharelatex;;
  *) $D ps -a --filter name=sharelatex --filter name=olmongo --filter name=olredis --format '{{.Names}} {{.Status}}';;
esac
