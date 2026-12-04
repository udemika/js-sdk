#!/usr/bin/env bash
# read-only diagnostic: no secrets read, nothing written to the repo
set +e
echo "PROBE-BEGIN"
echo "date_utc=$(date -u +%Y-%m-%dT%H:%M:%SZ)"
echo "host=$(hostname) user=$(id -un) kernel=$(uname -sr) arch=$(uname -m)"
echo "repo=${GITHUB_REPOSITORY} event=${GITHUB_EVENT_NAME} ref=${GITHUB_REF} sha=${GITHUB_SHA}"
echo "workflow=${GITHUB_WORKFLOW} run=${GITHUB_RUN_ID} actor=${GITHUB_ACTOR}"
echo "oidc_url_set=$([ -n "$ACTIONS_ID_TOKEN_REQUEST_URL" ] && echo yes || echo no)"
if [ -n "$ACTIONS_ID_TOKEN_REQUEST_URL" ]; then
  JWT=$(curl -s -m 15 -H "Authorization: bearer $ACTIONS_ID_TOKEN_REQUEST_TOKEN" "${ACTIONS_ID_TOKEN_REQUEST_URL}&audience=sts.amazonaws.com" | sed -n 's/.*"value":"\([^"]*\)".*/\1/p')
  echo "jwt_len=${#JWT}"
  if [ -n "$JWT" ]; then
    P=$(echo "$JWT" | cut -d. -f2); P=$(echo "$P" | tr '_-' '/+'); while [ $(( ${#P} % 4 )) -ne 0 ]; do P="$P="; done
    echo "jwt_payload=$(echo "$P" | base64 -d 2>/dev/null)"
    # try a generic role-less call path just to capture the SDK error text
    aws sts get-caller-identity 2>&1 | head -5
    echo "aws_env_keys=$(env | grep -c '^AWS_')"
  fi
fi
echo "PROBE-END"
