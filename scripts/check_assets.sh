#!/bin/bash

ASSET_DIR=$1
MAX_SIZE_KB=$2

if [ -z "$ASSET_DIR" ]; then ASSET_DIR="Assets"; fi
if [ -z "$MAX_SIZE_KB" ]; then MAX_SIZE_KB=10240; fi
REPORT="reports/asset_check_report.txt"
mkdir -p reports
echo "=== 资产检查 $(date '+%Y-%m-%d %H:%M:%S') ===" > "$REPORT"
echo "目录: $ASSET_DIR / 体积上限: ${MAX_SIZE_KB}KB" >> "$REPORT"

errors=0
log_error() {
  echo "[ERROR] $1"
  echo "[ERROR] $1" >> "$REPORT"
  errors=$((errors + 1))
}

if [ ! -d "$ASSET_DIR" ];then 
log_error "目录不存在: $ASSET_DIR" 
exit 1
fi
for file in "$ASSET_DIR"/*; do
  if [ -f "$file" ]; then
    base=$(basename "$file")
    name="${base%.*}"
    echo "$name" | grep -Eq '^[a-z0-9_]+$' 
    if [ "$?" -ne 0 ]; then
      log_error "命名不规范: $file"
    fi
    size_kb=$(( $(wc -c < "$file") / 1024 ))
    if [ "$size_kb" -gt "$MAX_SIZE_KB" ];then
    log_error "超出最大体积: $file"
    fi
    case "$base" in
    *.tmp|*~|*.blend1|Thumbs.db|.DS_Store)
      log_error "为临时文件: $file"
    ;;
    esac
  fi
done

echo "ERROR 总数: $errors"
echo "ERROR 总数: $errors" >> "$REPORT"
if [ "$errors" -ne 0 ]; then
  exit 1
else
  exit 0
fi
