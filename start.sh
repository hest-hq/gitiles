#!/bin/sh
set -e

GITILES_HOME="${GITILES_HOME:-/opt/gitiles}"

if [ "x$1" != "x" ]; then
	CONFIG_PATH="$1"
else
	CONFIG_PATH=/gitfiles.config
	cat > "$CONFIG_PATH" <<-EOF
	[gitiles]
		basePath = /home/git
		exportAll = true
		baseGitUrl = ${BASE_GIT_URL}:
		siteTitle  = Gitiles - ${SITE_TITLE}
		canonicalHostName = ${SITE_TITLE}
	EOF

	if [ -n "${GA_ID}" ]; then
		cat >> "$CONFIG_PATH" <<-EOF
		[google]
			analyticsId = UA-${GA_ID}
		EOF
	fi
fi

exec java \
	"-Dcom.google.gitiles.configPath=${CONFIG_PATH}" \
	"-Dcom.google.gitiles.sourcePath=${GITILES_HOME}" \
	-jar "${GITILES_HOME}/gitiles-dev.jar"
