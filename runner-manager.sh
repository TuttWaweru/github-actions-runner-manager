#!/bin/bash
# GitHub Actions Runner Manager

#RUNNER_DIR="$(cd "$(dirname "$0")" && pwd)"
RUNNER_DIR="/home/github-runner/shared-systems-actions-runner"
RUNNER_SCRIPT="$RUNNER_DIR/run.sh"
LOG_FILE="$RUNNER_DIR/runner.log"
PID_FILE="$RUNNER_DIR/runner.pid"

case "$1" in
  start)
    if [ -f "$PID_FILE" ] && kill -0 "$(cat "$PID_FILE")" 2>/dev/null; then
      echo "Runner is already running (PID: $(cat "$PID_FILE"))"
      exit 1
    fi
    nohup "$RUNNER_SCRIPT" > "$LOG_FILE" 2>&1 &
    echo $! > "$PID_FILE"
    echo "✅ Runner started (PID: $!)"
    echo "📋 Logs: $LOG_FILE"
    ;;
  stop)
    if [ ! -f "$PID_FILE" ]; then
      echo "❌ Runner is not running (no PID file found)"
      exit 1
    fi
    PID=$(cat "$PID_FILE")
    if kill -0 "$PID" 2>/dev/null; then
      kill "$PID"
      rm -f "$PID_FILE"
      echo "✅ Runner stopped (PID: $PID)"
    else
      echo "❌ Runner process not found (PID: $PID)"
      rm -f "$PID_FILE"
    fi
    ;;
  status)
    if [ -f "$PID_FILE" ] && kill -0 "$(cat "$PID_FILE")" 2>/dev/null; then
      PID=$(cat "$PID_FILE")
      echo "✅ Runner is running (PID: $PID)"
      ps -p "$PID" -o pid,cmd,etime
    else
      echo "❌ Runner is not running"
      [ -f "$PID_FILE" ] && rm -f "$PID_FILE"
    fi
    ;;
  logs)
    if [ -f "$LOG_FILE" ]; then
      tail -f "$LOG_FILE"
    else
      echo "❌ Log file not found: $LOG_FILE"
    fi
    ;;
  restart)
    $0 stop
    sleep 2
    $0 start
    ;;
  *)
    echo "GitHub Actions Runner Manager"
    echo ""
    echo "Usage: $0 {start|stop|status|logs|restart}"
    echo ""
    echo "Commands:"
    echo "  start   - Start the runner in background"
    echo "  stop    - Stop the running runner"
    echo "  status  - Check if runner is running"
    echo "  logs    - View runner logs (tail -f)"
    echo "  restart - Restart the runner"
    exit 1
    ;;
esac