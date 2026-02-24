#!/bin/bash
# OpenClaw Gateway Watchdog Manager
# Easy management commands for the watchdog service

SCRIPT_DIR="$HOME/.openclaw/scripts"
LOG_FILE="$HOME/.openclaw/logs/watchdog.log"
PLIST_NAME="com.openclaw.gateway-watchdog"

show_help() {
    echo "🐕 OpenClaw Gateway Watchdog Manager"
    echo ""
    echo "Usage: $0 [command]"
    echo ""
    echo "Commands:"
    echo "  status    - Check watchdog and gateway status"
    echo "  start     - Start the watchdog service"
    echo "  stop      - Stop the watchdog service"
    echo "  restart   - Restart the watchdog service"
    echo "  logs      - View watchdog logs"
    echo "  test      - Manually run watchdog check"
    echo "  uninstall - Remove watchdog service"
    echo "  help      - Show this help message"
}

check_status() {
    echo "🐕 OpenClaw Gateway Watchdog Status"
    echo "===================================="
    echo ""
    
    # Check if watchdog service is loaded
    if launchctl list | grep -q "$PLIST_NAME"; then
        echo "✅ Watchdog service: RUNNING"
        echo "   Check interval: Every 2 minutes"
    else
        echo "❌ Watchdog service: STOPPED"
    fi
    echo ""
    
    # Check gateway status
    echo "🔍 OpenClaw Gateway Status:"
    if openclaw gateway status 2>/dev/null; then
        echo "   ✅ Gateway is responding"
    else
        echo "   ❌ Gateway is not responding"
    fi
    echo ""
    
    # Show recent log entries
    echo "📝 Recent Watchdog Activity:"
    if [ -f "$LOG_FILE" ]; then
        tail -n 10 "$LOG_FILE" 2>/dev/null || echo "   No recent activity"
    else
        echo "   No logs yet"
    fi
}

start_watchdog() {
    echo "🚀 Starting OpenClaw Gateway Watchdog..."
    launchctl load ~/Library/LaunchAgents/$PLIST_NAME.plist 2>/dev/null
    launchctl start $PLIST_NAME 2>/dev/null
    sleep 1
    if launchctl list | grep -q "$PLIST_NAME"; then
        echo "✅ Watchdog started successfully"
        echo "   Monitoring gateway every 2 minutes"
    else
        echo "❌ Failed to start watchdog"
    fi
}

stop_watchdog() {
    echo "🛑 Stopping OpenClaw Gateway Watchdog..."
    launchctl stop $PLIST_NAME 2>/dev/null
    launchctl unload ~/Library/LaunchAgents/$PLIST_NAME.plist 2>/dev/null
    echo "✅ Watchdog stopped"
}

restart_watchdog() {
    echo "🔄 Restarting OpenClaw Gateway Watchdog..."
    stop_watchdog
    sleep 1
    start_watchdog
}

view_logs() {
    echo "📝 Watchdog Logs (press 'q' to exit):"
    echo "======================================"
    if [ -f "$LOG_FILE" ]; then
        tail -f "$LOG_FILE"
    else
        echo "No logs found. The watchdog may not have run yet."
    fi
}

run_test() {
    echo "🧪 Running manual watchdog check..."
    echo "===================================="
    bash "$SCRIPT_DIR/gateway-watchdog.sh"
}

uninstall_watchdog() {
    echo "🗑️  Uninstalling OpenClaw Gateway Watchdog..."
    stop_watchdog
    rm -f ~/Library/LaunchAgents/$PLIST_NAME.plist
    rm -f "$SCRIPT_DIR/gateway-watchdog.sh"
    rm -f "$SCRIPT_DIR/watchdog-manager.sh"
    echo "✅ Watchdog uninstalled"
    echo "   Logs preserved at: $HOME/.openclaw/logs/"
}

# Main
case "${1:-status}" in
    status)
        check_status
        ;;
    start)
        start_watchdog
        ;;
    stop)
        stop_watchdog
        ;;
    restart)
        restart_watchdog
        ;;
    logs)
        view_logs
        ;;
    test)
        run_test
        ;;
    uninstall)
        read -p "Are you sure you want to uninstall the watchdog? (y/N): " confirm
        if [[ $confirm == [yY] ]]; then
            uninstall_watchdog
        fi
        ;;
    help|--help|-h)
        show_help
        ;;
    *)
        echo "Unknown command: $1"
        show_help
        exit 1
        ;;
esac
