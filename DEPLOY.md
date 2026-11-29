# 发布 / 备份流程（DEPLOY）

本项目的源码与 APK 自动备份到私有 GitHub 仓库：
**https://github.com/zhuliu127/ASTRAL-TALE**

## 长期规则

每次更新 / 修改完程序后：
1. 源码自动上传到 GitHub（`main` 分支）；
2. 构建好的 APK 上传到对应版本的 **Release**；
3. 把 APK 文件交给用户。

## 一键发布

前置：设置环境变量 `GH_TOKEN`（GitHub 个人访问令牌，勿提交到仓库）。

```powershell
$env:GH_TOKEN = '<你的 token>'
cd D:\WorkBuddy\WorkBuddy\2026-11-08-09-22-32

# 升版本号 + 提交推送 + 构建 + 上传 Release
.\publish.ps1 -Message "更新说明" -Version "1.13.0"

# 沿用当前 pubspec 版本（仅递增 build 号）
.\publish.ps1 -Message "修复若干问题"

# 只提交推送源码，不构建 APK
.\publish.ps1 -Message "只改文档" -SkipBuild
```

## 手动流程（等价）

```bash
# 1. 提交推送源码
git add -A
git commit -m "说明"
git push origin main

# 2. 构建 APK（必须用 Git Bash + /d/dev/env.sh）
"C:\Program Files\Git\bin\bash.exe" -lc 'source /d/dev/env.sh && cd /d/WorkBuddy/WorkBuddy/2026-11-08-09-22-32/app && flutter build apk --release --split-per-abi && flutter build apk --release'

# 3. 产物位置
#   app/build/app/outputs/flutter-apk/app-release.apk              (通用)
#   app/build/app/outputs/flutter-apk/app-arm64-v8a-release.apk    (ARM64)
# 用 GitHub API 创建 Release 并上传（见 publish.ps1）
```

## 备注
- Release 资源文件名统一用 ASCII：`ASTRAL-TALE-<tag>-arm64.apk`（自 2026-11-29 起只用 arm64；历史 release 仍为 `xingmingwuyu-*` 名，保留不动）。
- 源码仓库不提交 APK / build / .dart_tool（见 `.gitignore`）。
- 构建环境：JDK17、Android SDK、Flutter 3.47.9，均在 `D:\dev`。
