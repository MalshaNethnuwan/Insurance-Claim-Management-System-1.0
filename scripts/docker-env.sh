# Sourced by the Jenkinsfile before tool commands.
# Makes Docker Desktop / Homebrew tools work inside Mac Jenkins. Harmless on Ubuntu.

# Tool locations: Homebrew (terraform, ansible), Docker Desktop (user + system installs)
export PATH="/opt/homebrew/bin:/usr/local/bin:$HOME/.docker/bin:/Applications/Docker.app/Contents/Resources/bin:$PATH"

# Separate Docker config per workspace (avoids the Mac credential helper popup)
if [ -n "$DOCKER_CONFIG" ]; then
    mkdir -p "$DOCKER_CONFIG"
    # Let docker find buildx/compose plugins that ship inside Docker Desktop
    if [ -d /Applications/Docker.app/Contents/Resources/cli-plugins ] && [ ! -f "$DOCKER_CONFIG/config.json" ]; then
        echo '{"cliPluginsExtraDirs":["/Applications/Docker.app/Contents/Resources/cli-plugins"]}' > "$DOCKER_CONFIG/config.json"
    fi
fi

# Docker Desktop socket when /var/run/docker.sock is not available
if [ -z "$DOCKER_HOST" ] && [ ! -S /var/run/docker.sock ] && [ -S "$HOME/.docker/run/docker.sock" ]; then
    export DOCKER_HOST="unix://$HOME/.docker/run/docker.sock"
fi
