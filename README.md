# game-build-pipeline

Git 提交触发 Jenkins 自动拉取代码，执行 Shell 资产检查脚本，按退出码判定构建红绿，并归档检查报告。

## 目录结构

```
Jenkinsfile                    声明式流水线定义，由 Jenkins 从 SCM 读取
scripts/check_assets.sh        资产检查脚本（bash）
Assets_ok/                     合规素材，用于构建通过
Assets_bad/                    含 3 个故意违规文件的素材，用于构建失败
reports/                       运行产物目录，已被 .gitignore 忽略
```

## 资产检查脚本

本地运行（在仓库根目录）：

```bash
bash scripts/check_assets.sh Assets_ok 1
echo "退出码=$?"
```

参数：第 1 个参数是待检查目录（默认 Assets），第 2 个参数是单文件体积上限，单位 KB（默认 10240）。

三条检查规则：

**命名**：去掉扩展名后的文件名必须匹配 ^[a-z0-9\_]+$，即只允许小写字母、数字、下划线

**体积**：文件字节数除以 1024 换算成 KB，超过上限即报错

**临时文件**：后缀为 .tmp、以 ~ 结尾、后缀为 .blend1 的文件，以及 Thumbs.db、.DS_Store，不允许入库

脚本用 log_error 统一做三件事：屏幕打印 [ERROR]、追加写入报告、错误计数加一。末尾按错误总数决定 exit 0 或 exit 1。报告写在 reports/asset_check_report.txt：开头用 > 覆盖，之后用 >> 追加。

对照验证：

```bash
bash scripts/check_assets.sh Assets_ok 1; echo "退出码=$?"    # 0 条错误，退出码 0
bash scripts/check_assets.sh Assets_bad 1; echo "退出码=$?"   # 3 条错误，退出码 1
```

## Jenkins 流水线

任务类型 **Pipeline script from SCM**：

- Repository URL：<https://github.com/yulilililili/game-build-pipeline.git>
- Script Path：Jenkinsfile
- 触发：Poll SCM，日程表 H/2 * * * \*，约每 2 分钟检查一次 main 上的新提交

Jenkinsfile 分两个 stage：Checkout 打印当前提交（git log --oneline -1），Asset Check 调用检查脚本。post 区里：

- always → archiveArtifacts 归档 reports/asset_check_report.txt，所以构建红了也有报告可看
- success / failure → 各打印一行结果提示

失败链路：exit 1 → bat 步骤失败 → 当前 stage 失败 → 后续 stage 跳过 → Finished: FAILURE。日志里带方括号的第一个 [ERROR] 是原因，末尾的 ERROR: script returned exit code 1 是结果。

构建机是 Windows，bat 步骤里通过绝对路径调用 Git for Windows 自带的 bash.exe 执行 .sh（见 Jenkinsfile 第 18 行）。换机器时需要替换这一行的解释器路径，其余路径均相对仓库根目录。

## Unity 命令行出包（本地验证）

尚未接入流水线，当前只在本机用命令行验证过出包：

```bash
"UNITY_EXE" -batchmode -quit -projectPath "PROJECT_PATH" -buildWindows64Player "OUTPUT_DIR/game.exe" -logFile "OUTPUT_DIR/build.log"
```

上面三个大写词是占位符，替换成实际路径时保留两侧引号。参数含义：-batchmode 无界面、-quit 跑完退出、-projectPath 输入项目、-buildWindows64Player 输出播放器、-logFile 完整日志。构建场景由项目的 ProjectSettings/EditorBuildSettings.asset 决定，平台模块来自 Editor 的 PlaybackEngines 目录。

产物是 game.exe 加 game_Data/ 等一整个目录（场景、资源、程序集、运行时库），不是单个 exe。判定成功看 build.log 里的 Build Finished, Result: Success. 和退出码，不只看有没有 Error 字样。

本机实测值（换机器需替换）：

| 占位符          | 值                                               |
| ------------ | ----------------------------------------------- |
| UNITY_EXE    | E:/unity/unity i/2022.3.59f1c1/Editor/Unity.exe |
| PROJECT_PATH | E:/unity/unity r/My project                     |
| OUTPUT_DIR   | E:/unity-builds                                 |

注意产物不要放在项目的 Assets/ 下，否则会被 Unity 当成资源重新导入。
