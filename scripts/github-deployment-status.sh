#!/usr/bin/env bash
# Sets the state of the GitHub deployment created earlier in the Azure
# pipeline (azure-pipelines.yml, D27).
#
# Usage: bash scripts/github-deployment-status.sh <in_progress|success|failure>
# Environment:
#   GITHUB_API_URL        optional, defaults to https://api.github.com (tests)
#   GITHUB_TOKEN          fine-grained token with "Deployments: Read and write"
#   GITHUB_REPOSITORY     owner/repo
#   GITHUB_DEPLOYMENT_ID  id of the deployment (set by the "create" step)
#   SITE_URL              the live site, shown on GitHub for the environment
# No link to the Azure run: the Azure DevOps project is private, and the link
# would only show its organization name on the public repository.
set -euo pipefail

state="${1:?usage: $0 <in_progress|success|failure>}"
case "$state" in
	in_progress | success | failure) ;;
	*)
		echo "Unknown state: $state" >&2
		exit 2
		;;
esac

body=$(jq -n --arg state "$state" --arg env_url "$SITE_URL" \
	'{state: $state, environment: "production", environment_url: $env_url}')

curl --silent --show-error --fail-with-body --max-time 20 \
	-X POST "${GITHUB_API_URL:-https://api.github.com}/repos/$GITHUB_REPOSITORY/deployments/$GITHUB_DEPLOYMENT_ID/statuses" \
	-H "Authorization: Bearer $GITHUB_TOKEN" \
	-H "Accept: application/vnd.github+json" \
	-H "X-GitHub-Api-Version: 2022-11-28" \
	-d "$body" >/dev/null

echo "GitHub deployment $GITHUB_DEPLOYMENT_ID: $state"
