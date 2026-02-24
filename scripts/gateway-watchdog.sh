#!/bin/bash
# OpenClaw Gateway Watchdog
# Checks gateway status, auto-restarts if down, sends notifications

# Configuration
GATEWAY_CHECK_URL="http://localhost:8080/status"  # Default gateway status endpoint
RESTART_COMMAND="openclaw gateway restart"
LOG_FILE="$HOME/.openclaw/logs/watchdog.log"
MAX_RETRIES=3
RETRY_DELAY=5

# Colors for logging
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Ensure log directory exists
mkdir -p "$(dirname "$LOG_FILE")"

# Logging function
log() {
    local level="$1"
    local message="$2"
    local timestamp=$(date '+%Y-%m-%d %H:%M:%S')
    echo "[$timestamp] [$level] $message" | tee -a "$LOG_FILE"
}

# Send notification via OpenClaw
send_notification() {
    local status="$1"
    local details="$2"
    
    # Create notification message
    local message="🚨 OpenClaw Gateway Watchdog Alert

Status: $status
Time: $(date '+%Y-%m-%d %H:%M:%S')
Details: $details

Host: $(hostname)
User: $(whoami)"

    # Try to send via openclaw notify command if available
    if command -v openclaw &> /dev/null; then
        # Send to default notification channel
        openclaw notify "$message" 2>/dev/null || true
    fi
    
    # Also try to use the message tool through a marker file
    local notify_file="$HOME/.openclaw/watchdog_alert.txt"
    echo "$message" > "$notify_file"
    
    log "INFO" "Notification sent: $status"
}

# Check if gateway is responding
check_gateway() {
    local attempt=$1
    
    # Try multiple methods to check gateway status
    
    # Method 1: Check if openclaw gateway status command works
    if openclaw gateway status &>/dev/null; then
        return 0
    fi
    
    # Method 2: Check if gateway process is running
    if pgrep -f "openclaw.*gateway" > /dev/null 2>&1; then
        # Process exists but may not be responding
        # Try to connect to the gateway port
        if nc -z localhost 8080 2>/dev/null || nc -z localhost 8081 2>/dev/null; then
            return 0
        fi
    fi
    
    # Method 3: Check common gateway ports
    for port in 8080 8081 3000 8000; do
        if nc -z localhost $port 2>/dev/null; then
            return 0
        fi
    done
    
    return 1
}

# Restart gateway
restart_gateway() {
    log "WARN" "Attempting to restart OpenClaw Gateway..."
    
    # Try graceful restart first
    openclaw gateway stop 2>/dev/null || true
    sleep 2
    
    # Kill any remaining processes
    pkill -f "openclaw.*gateway" 2>/dev/null || true
    sleep 1
    
    # Start gateway
    if openclaw gateway start; then
        log "INFO" "Gateway restarted successfully"
        return 0
    else
        log "ERROR" "Failed to restart gateway"
        return 1
    fi
}

# Main watchdog logic
main() {
    log "INFO" "=== OpenClaw Gateway Watchdog Started ==="
    
    # Check if openclaw is installed
    if ! command -v openclaw &> /dev/null; then
        log "ERROR" "OpenClaw command not found. Please ensure OpenClaw is installed."
        exit 1
    fi
    
    # Perform health check
    if check_gateway; then
        log "INFO" "✅ Gateway is healthy"
        # Clean up any previous alert files
        rm -f "$HOME/.openclaw/watchdog_alert.txt"
        exit 0
    fi
    
    # Gateway is down, attempt recovery
    log "WARN" "❌ Gateway is not responding"
    send_notification "DOWN" "Gateway not responding, attempting restart"
    
    # Try to restart with retries
    for attempt in $(seq 1 $MAX_RETRIES); do
        log "INFO" "Restart attempt $attempt of $MAX_RETRIES"
        
        if restart_gateway; then
            # Wait for gateway to fully start
            sleep 5
            
            # Verify restart was successful
            if check_gateway; then
                log "INFO" "✅ Gateway recovered successfully"
                send_notification "RECOVERED" "Gateway restarted and responding normally"
                exit 0
            fi
        fi
        
        log "WARN" "Restart attempt $attempt failed, waiting before retry..."
        sleep $RETRY_DELAY
    done
    
    # All retries exhausted
    log "ERROR" "❌ Failed to recover gateway after $MAX_RETRIES attempts"
    send_notification "CRITICAL" "Gateway down and auto-restart failed. Manual intervention required."
    exit 1
}

# Run main function
main "$@"
