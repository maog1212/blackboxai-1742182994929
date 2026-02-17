#!/usr/bin/env bash
# ============================================
# OpenClaw One-Click Deploy Script
# Supports: Linux / macOS / Windows (WSL2)
# Mobile-friendly web UI included
# ============================================

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m'

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

print_banner() {
    echo -e "${CYAN}"
    echo "  ============================================"
    echo "   OpenClaw One-Click Deploy"
    echo "   Personal AI Assistant - Mobile Ready"
    echo "  ============================================"
    echo -e "${NC}"
}

print_step() {
    echo -e "${GREEN}[Step $1]${NC} $2"
}

print_warn() {
    echo -e "${YELLOW}[Warning]${NC} $1"
}

print_error() {
    echo -e "${RED}[Error]${NC} $1"
}

# Check if a command exists
check_command() {
    if ! command -v "$1" &> /dev/null; then
        return 1
    fi
    return 0
}

# Install Docker if not present
install_docker() {
    print_step "1" "Checking Docker installation..."

    if check_command docker; then
        echo "  Docker is already installed: $(docker --version)"
    else
        echo "  Installing Docker..."
        curl -fsSL https://get.docker.com | sh
        sudo systemctl start docker 2>/dev/null || true
        sudo systemctl enable docker 2>/dev/null || true
        echo -e "  ${GREEN}Docker installed successfully${NC}"
    fi

    if check_command docker-compose || docker compose version &> /dev/null; then
        echo "  Docker Compose is available"
    else
        echo "  Installing Docker Compose..."
        sudo curl -L "https://github.com/docker/compose/releases/latest/download/docker-compose-$(uname -s)-$(uname -m)" \
            -o /usr/local/bin/docker-compose
        sudo chmod +x /usr/local/bin/docker-compose
        echo -e "  ${GREEN}Docker Compose installed successfully${NC}"
    fi
}

# Get local IP for mobile access
get_local_ip() {
    local ip=""
    # Try multiple methods to get the local IP
    ip=$(hostname -I 2>/dev/null | awk '{print $1}') || \
    ip=$(ifconfig 2>/dev/null | grep 'inet ' | grep -v '127.0.0.1' | head -1 | awk '{print $2}') || \
    ip=$(ip route get 1 2>/dev/null | awk '{print $7;exit}') || \
    ip="your-server-ip"
    echo "$ip"
}

# Configure environment
configure_env() {
    print_step "2" "Configuring environment..."

    cd "$SCRIPT_DIR"

    if [ ! -f .env ]; then
        cp .env.example .env

        echo ""
        echo -e "${CYAN}--- Configuration ---${NC}"
        echo ""

        # Proxy token for mobile access
        read -rp "Set a password for mobile web access [openclaw2024]: " proxy_token
        proxy_token="${proxy_token:-openclaw2024}"
        sed -i "s|PROXY_TOKEN=.*|PROXY_TOKEN=${proxy_token}|" .env

        echo ""
        echo -e "${YELLOW}Note: You will configure your AI model API key during the onboarding step.${NC}"
        echo ""
    else
        echo "  .env file already exists, skipping configuration"
    fi
}

# Run OpenClaw onboarding
run_onboard() {
    print_step "3" "Running OpenClaw initial setup (onboarding)..."
    echo ""
    echo -e "${YELLOW}This will guide you through selecting your AI model and API key.${NC}"
    echo -e "${YELLOW}Choose QuickStart for the fastest setup.${NC}"
    echo ""

    cd "$SCRIPT_DIR"

    # Run onboarding in interactive mode
    docker run --rm -it \
        -v openclaw-data:/root/.openclaw \
        -e TZ=Asia/Shanghai \
        1186258278/openclaw-zh:latest \
        openclaw onboard

    # Set gateway mode to allow LAN access (for mobile)
    docker run --rm \
        -v openclaw-data:/root/.openclaw \
        1186258278/openclaw-zh:latest \
        openclaw config set gateway.bind lan

    echo -e "  ${GREEN}Onboarding complete!${NC}"
}

# Start services
start_services() {
    print_step "4" "Starting OpenClaw services..."

    cd "$SCRIPT_DIR"

    # Use docker compose (v2) or docker-compose (v1)
    if docker compose version &> /dev/null 2>&1; then
        docker compose up -d --build
    else
        docker-compose up -d --build
    fi

    echo -e "  ${GREEN}Services started successfully!${NC}"
}

# Print access information
print_access_info() {
    local ip
    ip=$(get_local_ip)
    local gateway_port
    gateway_port=$(grep GATEWAY_PORT .env 2>/dev/null | cut -d= -f2)
    gateway_port="${gateway_port:-18789}"
    local mobile_port
    mobile_port=$(grep MOBILE_PORT .env 2>/dev/null | cut -d= -f2)
    mobile_port="${mobile_port:-3210}"

    echo ""
    echo -e "${CYAN}============================================${NC}"
    echo -e "${GREEN}  OpenClaw is running!${NC}"
    echo -e "${CYAN}============================================${NC}"
    echo ""
    echo -e "  ${CYAN}Desktop Dashboard:${NC}"
    echo -e "    http://localhost:${gateway_port}"
    echo -e "    http://${ip}:${gateway_port}"
    echo ""
    echo -e "  ${CYAN}Mobile Web UI (phone browser):${NC}"
    echo -e "    http://${ip}:${mobile_port}"
    echo ""
    echo -e "${YELLOW}  Tip: Open the Mobile Web UI link on your phone browser${NC}"
    echo -e "${YELLOW}  Make sure your phone is on the same WiFi network!${NC}"
    echo ""
    echo -e "${CYAN}============================================${NC}"
    echo ""
    echo -e "  Useful commands:"
    echo -e "    Stop:    cd ${SCRIPT_DIR} && docker compose down"
    echo -e "    Restart: cd ${SCRIPT_DIR} && docker compose restart"
    echo -e "    Logs:    cd ${SCRIPT_DIR} && docker compose logs -f"
    echo -e "    Update:  cd ${SCRIPT_DIR} && docker compose pull && docker compose up -d"
    echo ""
}

# Main flow
main() {
    print_banner

    # Parse arguments
    case "${1:-}" in
        --stop)
            cd "$SCRIPT_DIR"
            docker compose down 2>/dev/null || docker-compose down
            echo -e "${GREEN}OpenClaw stopped.${NC}"
            exit 0
            ;;
        --restart)
            cd "$SCRIPT_DIR"
            docker compose restart 2>/dev/null || docker-compose restart
            echo -e "${GREEN}OpenClaw restarted.${NC}"
            exit 0
            ;;
        --logs)
            cd "$SCRIPT_DIR"
            docker compose logs -f 2>/dev/null || docker-compose logs -f
            exit 0
            ;;
        --update)
            cd "$SCRIPT_DIR"
            docker compose pull 2>/dev/null || docker-compose pull
            docker compose up -d 2>/dev/null || docker-compose up -d
            echo -e "${GREEN}OpenClaw updated and restarted.${NC}"
            exit 0
            ;;
        --skip-onboard)
            install_docker
            configure_env
            start_services
            print_access_info
            exit 0
            ;;
    esac

    install_docker
    configure_env
    run_onboard
    start_services
    print_access_info
}

main "$@"
