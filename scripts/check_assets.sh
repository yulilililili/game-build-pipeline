#!/bin/bash
# 阶段一练习：资源规范检查（只用 runoob Shell 教程里的语法）
# 做法：只补下面标着 TODO 的地方，其余不用改。

ASSET_DIR=$1
MAX_SIZE_KB=$2

if [ -z "$ASSET_DIR" ]; then ASSET_DIR="Assets"; fi
if [ -z "$MAX_SIZE_KB" ]; then MAX_SIZE_KB=10240; fi
# TODO 1：如果没传参数，就给 ASSET_DIR 和 MAX_SIZE_KB 默认值
# 提示：if [ -z "$ASSET_DIR" ]; then ... fi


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
# TODO 2：目录不存在就调用 log_error 并 exit 1
# 提示：if [ ! -d "$ASSET_DIR" ]; then ... fi


for file in "$ASSET_DIR"/*; do
  if [ -f "$file" ]; then
    base=$(basename "$file")
    name="${base%.*}"
    # TODO 3：取去掉扩展名的文件名，存到 name
    # 提示：${base%.*}

    echo "$name" | grep -Eq '^[a-z0-9_]+$' 
    if [ "$?" -ne 0 ]; then
      log_error "命名不规范: $file"
    fi

    # TODO 4：命名只允许小写字母、数字、下划线，不合规就 log_error
    # 提示：echo "$name" | grep -Eq '^[a-z0-9_]+$' 之后用 $? 判断

    size_kb=$(( $(wc -c < "$file") / 1024 ))
    if [ "$size_kb" -gt "$MAX_SIZE_KB" ];then
    log_error "超出最大体积: $file"
    fi
    # TODO 5：算出文件体积（KB），超过 MAX_SIZE_KB 就 log_error
    # 提示：size_kb=$(( $(wc -c < "$file") / 1024 ))

    case "$base" in
    *.tmp|*~|*.blend1|Thumbs.db|.DS_Store)
      log_error "为临时文件: $file"
    ;;
    # TODO 6：如果是临时/备份文件（*.tmp、*~、*.blend1、Thumbs.db、.DS_Store）就 log_error
    # 提示：case "$base" in 模式) ... ;; esac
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
