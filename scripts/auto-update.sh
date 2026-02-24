#!/bin/bash
# OpenClaw 自动更新脚本（每3天）
# 执行更新并记录日志

LOG_FILE="$HOME/.openclaw/logs/auto-update.log"
mkdir -p "$(dirname "$LOG_FILE")"

echo "[$(date '+%Y-%m-%d %H:%M:%S')] 开始检查 OpenClaw 更新..." | tee -a "$LOG_FILE"

# 执行更新（非交互模式，不自动重启 gateway）
if openclaw update --yes --no-restart --timeout 1800 2>&1 | tee -a "$LOG_FILE"; then
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] ✅ 更新成功" | tee -a "$LOG_FILE"
    
    # 发送通知（如果 gateway 可用）
    openclaw notify "✅ OpenClaw 自动更新完成\n\n时间: $(date '+%Y-%m-%d %H:%M:%S')\n请手动重启 gateway 以应用更新: openclaw gateway restart" 2>/dev/null || true
else
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] ❌ 更新失败" | tee -a "$LOG_FILE"
    
    # 发送失败通知
    openclaw notify "⚠️ OpenClaw 自动更新失败\n\n时间: $(date '+%Y-%m-%d %H:%M:%S')\n请查看日志: ~/.openclaw/logs/auto-update.log" 2>/dev/null || true
fi

echo "[$(date '+%Y-%m-%d %H:%M:%S')] 更新检查完成" | tee -a "$LOG_FILE"
echo "---" | tee -a "$LOG_FILE"
