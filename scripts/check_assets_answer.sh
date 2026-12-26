#!/bin/bash
# 阶段一参考答案：资源规范检查脚本
# 学法：照着这个文件逐行敲进 check_assets.sh，边敲边读注释；
#       敲完跑通后，合上答案，对着骨架里的 7 个 TODO 自己补一遍。

ASSET_DIR=$1        # 第 1 个命令行参数：要检查的目录
MAX_SIZE_KB=$2      # 第 2 个命令行参数：单文件体积上限（KB）

# 没传参数就给默认值（-z 判断空字符串）
if [ -z "$ASSET_DIR" ]; then
  ASSET_DIR="Assets"
fi
if [ -z "$MAX_SIZE_KB" ]; then
  MAX_SIZE_KB=20480

fi

REPORT="reports/asset_check_report.txt"
mkdir -p reports    # 【补充】建目录，已存在也不报错

# > 覆盖写、>> 追加写；$(...) 先执行 date 拿到时间字符串
echo "=== 资产检查 $(date '+%Y-%m-%d %H:%M:%S') ===" > "$REPORT"
echo "目录: $ASSET_DIR / 体积上限: ${MAX_SIZE_KB}KB" >> "$REPORT"

errors=0            # 错误计数器

# 定义一个报错函数：屏幕打印一份、报告追加一份、计数 +1
log_error() {
  echo "[ERROR] $1"              # $1 是传给函数的第 1 个参数
  echo "[ERROR] $1" >> "$REPORT"
  errors=$((errors + 1))        # $(( )) 整数运算
}

# 目录不存在就没法检查，直接报错并退出（exit 1 = 失败）
if [ ! -d "$ASSET_DIR" ]; then
  log_error "目录不存在: $ASSET_DIR"
  exit 1
fi

# 【补充】"$ASSET_DIR"/* 展开为该目录下所有文件路径；双引号保住空格
for file in "$ASSET_DIR"/*; do
  if [ -f "$file" ]; then       # 只处理普通文件（顺便挡掉空目录的字面量 *）
    base=$(basename "$file")    # 【补充】basename 取路径最后一段，如 Bad Name.png
    name="${base%.*}"           # 【补充】从末尾删掉 .扩展名，Bad Name.png -> Bad Name

    # 规则 1：命名只允许小写字母、数字、下划线
    # 【补充】管道 | 把名字传给 grep，-E 启用扩展正则，-q 只看退出码
    echo "$name" | grep -Eq '^[a-z0-9_]+$'
    if [ "$?" -ne 0 ]; then     # $? 是上一条命令退出码，非 0 = 不合规
      log_error "命名不规范: $file"
    fi

    # 规则 2：单文件体积不能超过上限
    # 【补充】wc -c 数字节数；< 把文件喂给它；外层 $(( )) 除以 1024 得 KB
    size_kb=$(( $(wc -c < "$file") / 1024 ))
    if [ "$size_kb" -gt "$MAX_SIZE_KB" ]; then
      log_error "文件过大 (${size_kb}KB > ${MAX_SIZE_KB}KB): $file"
    fi

    # 规则 3：禁止临时/备份文件（case 模式里的 * 是通配符）
    case "$base" in
      *~|*.tmp|*.blend1|Thumbs.db|.DS_Store)
        log_error "禁止的临时文件: $file" ;;
    esac
  fi
done

echo "ERROR 总数: $errors"
echo "ERROR 总数: $errors" >> "$REPORT"

# 退出码给 Jenkins 看：0 = 通过，1 = 阻断构建
if [ "$errors" -eq 0 ]; then
  exit 0
else
  exit 1
fi
