#!/bin/bash
# 青龙任务「执行前」随机延迟脚本
# 默认随机延迟 5~20 分钟（300~1200 秒）
# 开始时输出本次随机到的睡眠时间，之后每隔 30s 输出已等待时间和剩余时间
#
# 用法（按优先级）：
#   1) 位置参数（单位：分钟）：bash random-delay.sh 2 10   → 2~10 分钟（120~600 秒）
#   2) 环境变量（单位：秒）：  DELAY_MIN=120 DELAY_MAX=600 bash random-delay.sh
#   3) 都不传：默认 5~20 分钟（300~1200 秒）
#
# 示例：电信任务「执行前」填
#   bash /ql/data/scripts/random-delay/random-delay.sh 2 10

DEFAULT_MIN=300
DEFAULT_MAX=1200

usage() {
    echo "[随机延迟] 用法: random-delay.sh [最小分钟 最大分钟]（默认 5~20 分钟）；或设置 DELAY_MIN/DELAY_MAX（秒）"
}

# 1) 位置参数优先：两个整数，单位分钟
if [ "$#" -eq 2 ]; then
    if [[ "$1" =~ ^[0-9]+$ && "$2" =~ ^[0-9]+$ ]]; then
        MIN_DELAY=$((10#$1 * 60))
        MAX_DELAY=$((10#$2 * 60))
    else
        echo "[随机延迟] 参数非法（MIN=$1, MAX=$2），需要两个非负整数分钟，使用默认 5~20 分钟"
        usage
        MIN_DELAY=$DEFAULT_MIN
        MAX_DELAY=$DEFAULT_MAX
    fi
elif [ "$#" -eq 0 ]; then
    # 2) 无参数时兼容旧的环境变量（秒）
    MIN_DELAY=${DELAY_MIN:-$DEFAULT_MIN}
    MAX_DELAY=${DELAY_MAX:-$DEFAULT_MAX}
else
    echo "[随机延迟] 参数个数错误（收到 $# 个），使用默认 5~20 分钟"
    usage
    MIN_DELAY=$DEFAULT_MIN
    MAX_DELAY=$DEFAULT_MAX
fi

# 参数合法性检查
if ! [[ "$MIN_DELAY" =~ ^[0-9]+$ && "$MAX_DELAY" =~ ^[0-9]+$ ]] || [ "$MIN_DELAY" -gt "$MAX_DELAY" ]; then
    echo "[随机延迟] 参数非法（MIN=$MIN_DELAY 秒, MAX=$MAX_DELAY 秒），使用默认 300~1200 秒（5~20 分钟）"
    MIN_DELAY=$DEFAULT_MIN
    MAX_DELAY=$DEFAULT_MAX
fi

# 生成 [MIN, MAX] 闭区间内的随机秒数
delay=$((RANDOM % (MAX_DELAY - MIN_DELAY + 1) + MIN_DELAY))

fmt() { # 把秒格式化为 X分X秒
    printf '%d分%d秒' $(($1 / 60)) $(($1 % 60))
}

echo "[随机延迟] $(date '+%F %T') 本次随机到的睡眠时间：${delay} 秒（$(fmt "$delay")）"

# 每隔 30s 输出进度，直到等待结束
elapsed=0
while [ "$elapsed" -lt "$delay" ]; do
    sleep 30
    elapsed=$((elapsed + 30))
    [ "$elapsed" -gt "$delay" ] && elapsed=$delay
    remaining=$((delay - elapsed))
    if [ "$remaining" -eq 0 ]; then
        echo "[随机延迟] $(date '+%F %T') 已等待 $(fmt "$elapsed") / 剩余 0秒，延迟结束，开始执行任务"
    else
        echo "[随机延迟] $(date '+%F %T') 已等待 $(fmt "$elapsed") / 剩余 $(fmt "$remaining")"
    fi
done