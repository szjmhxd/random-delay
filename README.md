# random-delay

青龙面板任务「执行前」随机延迟脚本：把一个固定 cron 任务打散到随机时间执行，并把等待进度写进日志。

## 特性

- 默认随机延迟 **5~20 分钟**（300~1200 秒）
- 支持位置参数按分钟指定范围：`bash random-delay.sh 2 10`
- 兼容环境变量按秒指定：`DELAY_MIN=120 DELAY_MAX=600 bash random-delay.sh`
- 位置参数优先级高于环境变量
- 每 30 秒输出一行「已等待 / 剩余」，延迟结束打印「开始执行任务」
- 纯 Bash，无外部依赖，Alpine / Debian 青龙容器均可运行

## 快速使用

把脚本放到青龙脚本目录，例如 `/ql/data/scripts/random-delay/random-delay.sh`，然后在需要错峰的任务里把「执行前」填成：

```bash
# 默认 5~20 分钟
bash /ql/data/scripts/random-delay/random-delay.sh

# 电信任务：2~10 分钟
bash /ql/data/scripts/random-delay/random-delay.sh 2 10

# 临时改用环境变量（单位：秒）
DELAY_MIN=60 DELAY_MAX=600 bash /ql/data/scripts/random-delay/random-delay.sh
```

> 不要写 `task ` 前缀；「执行前」钩子本身只接受 shell 命令。

### 让 Python 任务实时输出延迟日志

青龙 v2.22.0 对 `.py` 任务的「执行前」输出有缓冲，日志会等到延迟结束后一次性显示。可以用一层 shell 启动器把 Python 任务套壳运行：

```bash
bash /ql/data/scripts/qinglong-cron-plan/run_py_task.sh my/your_task.py
```

该启动器由 `szjmhxd/qinglong-scripts` 的 `qinglong-cron-plan/` 提供，会在原脚本目录运行 `python3`，不改变脚本内的 `__file__` 相对路径语义。

## 参数规则

| 输入方式 | 单位 | 示例 | 结果 |
|---|---|---|---|
| 位置参数 2 个 | 分钟 | `random-delay.sh 2 10` | 120~600 秒 |
| 环境变量 `DELAY_MIN` / `DELAY_MAX` | 秒 | `DELAY_MIN=120 DELAY_MAX=600` | 120~600 秒 |
| 无参数 | 秒（默认） | `random-delay.sh` | 300~1200 秒 |

参数非法（非整数、下限大于上限、参数个数不对）时打印提示并回退到默认 5~20 分钟。

## 许可

MIT License，详见 `LICENSE`。