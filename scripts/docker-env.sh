
# Sourced by the Jenkinsfile before tool commands.
# Supports Docker Desktop on Mac and Rootless Docker on Ubuntu.

# Tool locations
export PATH="/opt/homebrew/bin:/usr/local/bin:$HOME/.docker/bin:/Applications/Docker.app/Contents/Resources/bin:$PATH"

# Separate Docker config per workspace
if [ -n "$DOCKER_CONFIG" ]; then
    mkdir -p "$DOCKER_CONFIG"

    if [ -d /Applications/Docker.app/Contents/Resources/cli-plugins ] && [ ! -f "$DOCKER_CONFIG/config.json" ]; then
        echo '{"cliPluginsExtraDirs":["/Applications/Docker.app/Contents/Resources/cli-plugins"]}' > "$DOCKER_CONFIG/config.json"
    fi
fi

# Docker socket configuration
if [ -z "$DOCKER_HOST" ]; then

    # Linux Rootless Docker
    if [ -n "$XDG_RUNTIME_DIR" ] && [ -S "$XDG_RUNTIME_DIR/docker.sock" ]; then
        export DOCKER_HOST="unix://$XDG_RUNTIME_DIR/docker.sock"

    # Docker Desktop user socket
    elif [ -S "$HOME/.docker/run/docker.sock" ]; then
        export DOCKER_HOST="unix://$HOME/.docker/run/docker.sock"

    # Linux system Docker socket
    elif [ -S /var/run/docker.sock ]; then
        export DOCKER_HOST="unix:///var/run/docker.sock"

    else
        echo "ERROR: Docker socket not found"
        exit 1
    fi
fi

echo "Using Docker host: $DOCKER_HOST"
docker info
