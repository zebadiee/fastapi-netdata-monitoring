#!/bin/bash

# Color codes for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Configuration
PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MAX_WAIT_TIME=60
CHECK_INTERVAL=5

# Print with color
print_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

# Print banner
print_banner() {
    echo -e "${BLUE}"
    echo "╔══════════════════════════════════════════════════════════╗"
    echo "║                                                          ║"
    echo "║     FastAPI + Netdata Monitoring Solution Launcher      ║"
    echo "║                                                          ║"
    echo "╚══════════════════════════════════════════════════════════╝"
    echo -e "${NC}"
}

# Check if Docker is installed and accessible
check_docker() {
    print_info "Checking Docker availability..."
    
    if ! command -v docker &> /dev/null; then
        print_error "Docker is not installed or not in PATH"
        print_info "Please install Docker: https://docs.docker.com/get-docker/"
        return 1
    fi
    
    if ! docker ps &> /dev/null; then
        print_error "Docker daemon is not running or you don't have permission to access it"
        print_info "Please start Docker or add your user to the docker group"
        print_info "To add user to docker group: sudo usermod -aG docker \$USER"
        print_info "Then log out and log back in"
        return 1
    fi
    
    print_success "Docker is available"
    return 0
}

# Check if Docker Compose is installed
check_docker_compose() {
    print_info "Checking Docker Compose availability..."
    
    if docker compose version &> /dev/null; then
        print_success "Docker Compose (plugin) is available"
        COMPOSE_CMD="docker compose"
        return 0
    elif command -v docker-compose &> /dev/null; then
        print_success "Docker Compose (standalone) is available"
        COMPOSE_CMD="docker-compose"
        return 0
    else
        print_error "Docker Compose is not installed"
        print_info "Please install Docker Compose: https://docs.docker.com/compose/install/"
        return 1
    fi
}

# Stop and remove existing containers
cleanup() {
    print_info "Cleaning up existing containers..."
    cd "$PROJECT_DIR"
    $COMPOSE_CMD down -v 2>/dev/null || true
    print_success "Cleanup completed"
}

# Build and start services
start_services() {
    print_info "Building and starting services..."
    cd "$PROJECT_DIR"
    
    if $COMPOSE_CMD up -d --build; then
        print_success "Services started successfully"
        return 0
    else
        print_error "Failed to start services"
        return 1
    fi
}

# Wait for a service to be ready
wait_for_service() {
    local service_name=$1
    local url=$2
    local max_wait=$3
    local elapsed=0
    
    print_info "Waiting for $service_name to be ready..."
    
    while [ $elapsed -lt $max_wait ]; do
        if curl -sf "$url" > /dev/null 2>&1; then
            print_success "$service_name is ready!"
            return 0
        fi
        
        echo -n "."
        sleep $CHECK_INTERVAL
        elapsed=$((elapsed + CHECK_INTERVAL))
    done
    
    echo ""
    print_error "$service_name did not become ready within ${max_wait}s"
    return 1
}

# Verify FastAPI is running
verify_fastapi() {
    print_info "Verifying FastAPI application..."
    
    if ! wait_for_service "FastAPI" "http://localhost:8000/health" $MAX_WAIT_TIME; then
        return 1
    fi
    
    # Test metrics endpoint
    if curl -sf http://localhost:8000/metrics | grep -q "fastapi_requests_total"; then
        print_success "FastAPI metrics endpoint is working"
    else
        print_warning "FastAPI is running but metrics might not be properly configured"
    fi
    
    return 0
}

# Verify Netdata is running
verify_netdata() {
    print_info "Verifying Netdata dashboard..."
    
    if ! wait_for_service "Netdata" "http://localhost:19999" $MAX_WAIT_TIME; then
        return 1
    fi
    
    # Wait a bit more for Netdata to fully initialize and start collecting metrics
    print_info "Waiting for Netdata to initialize metrics collection..."
    sleep 10
    
    # Check if Netdata can access FastAPI metrics
    if docker exec netdata_monitor curl -sf http://fastapi:8000/metrics > /dev/null 2>&1; then
        print_success "Netdata can access FastAPI metrics"
    else
        print_warning "Netdata might have issues accessing FastAPI metrics"
    fi
    
    return 0
}

# Generate some test traffic
generate_test_traffic() {
    print_info "Generating test traffic to populate metrics..."
    
    for i in {1..10}; do
        curl -sf http://localhost:8000/ > /dev/null 2>&1
        curl -sf http://localhost:8000/process > /dev/null 2>&1
        curl -sf http://localhost:8000/stats > /dev/null 2>&1
        sleep 0.5
    done
    
    print_success "Test traffic generated"
}

# Show container status
show_status() {
    print_info "Container status:"
    cd "$PROJECT_DIR"
    $COMPOSE_CMD ps
}

# Show logs
show_logs() {
    print_info "Recent logs:"
    cd "$PROJECT_DIR"
    $COMPOSE_CMD logs --tail=20
}

# Print success message with instructions
print_success_message() {
    echo ""
    echo -e "${GREEN}╔══════════════════════════════════════════════════════════╗${NC}"
    echo -e "${GREEN}║                                                          ║${NC}"
    echo -e "${GREEN}║            🎉 Setup completed successfully! 🎉           ║${NC}"
    echo -e "${GREEN}║                                                          ║${NC}"
    echo -e "${GREEN}╚══════════════════════════════════════════════════════════╝${NC}"
    echo ""
    echo -e "${BLUE}📊 Access your services:${NC}"
    echo ""
    echo -e "  ${GREEN}➜${NC} FastAPI Application:  ${YELLOW}http://localhost:8000${NC}"
    echo -e "  ${GREEN}➜${NC} FastAPI API Docs:     ${YELLOW}http://localhost:8000/docs${NC}"
    echo -e "  ${GREEN}➜${NC} Prometheus Metrics:   ${YELLOW}http://localhost:8000/metrics${NC}"
    echo -e "  ${GREEN}➜${NC} Netdata Dashboard:    ${YELLOW}http://localhost:19999${NC}"
    echo ""
    echo -e "${BLUE}🔧 Useful commands:${NC}"
    echo ""
    echo -e "  ${GREEN}➜${NC} View logs:            ${YELLOW}cd $PROJECT_DIR && $COMPOSE_CMD logs -f${NC}"
    echo -e "  ${GREEN}➜${NC} Stop services:        ${YELLOW}cd $PROJECT_DIR && $COMPOSE_CMD down${NC}"
    echo -e "  ${GREEN}➜${NC} Restart services:     ${YELLOW}cd $PROJECT_DIR && $COMPOSE_CMD restart${NC}"
    echo -e "  ${GREEN}➜${NC} View container stats: ${YELLOW}docker stats${NC}"
    echo ""
    echo -e "${BLUE}💡 Tips:${NC}"
    echo ""
    echo -e "  • Visit the Netdata dashboard and look for 'prometheus_fastapi_app' charts"
    echo -e "  • Generate traffic by visiting http://localhost:8000/process multiple times"
    echo -e "  • Check application stats at http://localhost:8000/stats"
    echo ""
}

# Print failure message
print_failure_message() {
    echo ""
    echo -e "${RED}╔══════════════════════════════════════════════════════════╗${NC}"
    echo -e "${RED}║                                                          ║${NC}"
    echo -e "${RED}║              ❌ Setup failed - see above ❌              ║${NC}"
    echo -e "${RED}║                                                          ║${NC}"
    echo -e "${RED}╚══════════════════════════════════════════════════════════╝${NC}"
    echo ""
    echo -e "${BLUE}🔍 Troubleshooting steps:${NC}"
    echo ""
    echo -e "  1. Check logs:         ${YELLOW}cd $PROJECT_DIR && $COMPOSE_CMD logs${NC}"
    echo -e "  2. Check containers:   ${YELLOW}docker ps -a${NC}"
    echo -e "  3. Try cleanup:        ${YELLOW}cd $PROJECT_DIR && $COMPOSE_CMD down -v${NC}"
    echo -e "  4. Try again:          ${YELLOW}cd $PROJECT_DIR && ./launch.sh${NC}"
    echo ""
    echo -e "  If issues persist, check the README.md for more troubleshooting tips"
    echo ""
}

# Main execution
main() {
    print_banner
    
    # Change to project directory
    cd "$PROJECT_DIR"
    
    # Check prerequisites
    if ! check_docker || ! check_docker_compose; then
        print_failure_message
        exit 1
    fi
    
    # Cleanup existing containers
    cleanup
    
    # Start services
    if ! start_services; then
        print_failure_message
        show_logs
        exit 1
    fi
    
    # Verify services
    if ! verify_fastapi || ! verify_netdata; then
        print_error "Service verification failed"
        show_status
        show_logs
        print_failure_message
        exit 1
    fi
    
    # Generate test traffic
    generate_test_traffic
    
    # Show final status
    show_status
    
    # Print success message
    print_success_message
    
    exit 0
}

# Run main function
main "$@"
