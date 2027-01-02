# 本地定制说明（custom 分支，前端仓库）

> 本仓库是 [QEStudio/dst-management-platform-web](https://github.com/QEStudio/dst-management-platform-web) 的前端 fork，
> 基于上游 [miracleEverywhere/dst-management-platform-web](https://github.com/miracleEverywhere/dst-management-platform-web) 维护，
> 面向 **Simpfun 容器运行环境** 定制。**Agent 请先读同目录的 [`AGENT.md`](AGENT.md)**（本地分支/同步/构建交付纪律）。

## 分支与远端策略（保证后续上游更新可低冲突同步）

| 名称 | 是什么 | 规则 |
|---|---|---|
| `upstream` 远端 | 上游原仓库 `miracleEverywhere/dst-management-platform-web` | 只 fetch，不 push |
| `master` 分支 | 上游镜像 | **只快进**到 `upstream/master`，不放任何自有提交 |
| `custom` 分支 | 我们全部的定制（已推送 `origin/custom` 并设置跟踪） | 所有自有改动只进这个分支；GitHub 默认分支建议设为 `custom` |
| `feature/<名字>` | 单个新功能的主题分支 | 从 `custom` 切出，做完 merge 回 `custom` |
| `origin` 远端 | 本项目的 fork：`QEStudio/dst-management-platform-web` | 推 `custom`（及需要的 feature 分支），不要把 `custom` 推成 fork 的 master 镜像 |

同步上游：

```bash
./custom/status.sh                 # 先体检：落后几个提交、我们改了哪些上游文件
./custom/sync-upstream.sh --dry-run # 预演，只报告不改分支
./custom/sync-upstream.sh --check  # 正式同步（已跟踪远端自动 merge；自动留 backup 分支）
```

若还没有 fork（本仓库已配好，无需重复）：

```bash
git remote add origin https://github.com/QEStudio/dst-management-platform-web.git
git push -u origin custom          # 只推 custom，不要推 master
```

## 项目有什么（前端）

- Vue 3 + Vite 8 + Vuetify 3 + Pinia 3 + Vue Router 4（Hash 模式）+ Vue I18n + ECharts + Axios
- 同一套源码产出两种构建形态：
  - **standard**：`pnpm run build` → `dist/`，完整页面（房间列表、游戏管理、工具、平台设置等），产物最终复制到后端 `embedFS/dist/`
  - **lite**：`pnpm run build:lite` → `dist-lite/`，精简页面（登录、控制面板、房间配置、地面/洞穴、模组与日志），产物复制到后端 `lite/dist-lite/`
- 菜单/路由由后端返回的菜单树动态生成，菜单里的 `component` 必须能映射到 `src/views/<component>.vue`
- 接口在 `src/api/`（lite 在 `src/api/lite.js`），统一 Axios 基址 `/api/v3`，带 `X-DMP-TOKEN` 和 `X-I18n-Lang`
- 详细目录说明、ESLint 规则、standard/lite 边界见仓库根目录 `AGENTS.md`

## 怎么加功能（简版，详细步骤见 `custom/AGENT.md`）

```bash
git switch custom && git pull --ff-only origin custom
git switch -c feature/<name>
# 改 src/views/**、src/api/**、src/languages/** 等
pnpm exec eslint <改动文件>
pnpm run build               # standard
pnpm run build:lite          # lite（如涉及）
```

1. 先看本地后端仓库 `../dst-management-platform-api` 的接口契约（路径、字段、错误码、菜单 `component`）
2. 新页面放 `src/views/...`，新接口放 `src/api/...`，新文案 zh/en 同步维护
3. 每次都要判断是否同步 lite（`src/views/lite/**`、`src/api/lite.js`，共享组件加 `IsLite` 分支）
4. 不要把 `dist/`、`dist-lite/`、`node_modules/` 提交进仓库；前端产物由后端仓库单独提交

## 构建并复制到本地后端

本仓库不在 `Makefile` 默认的 `FRONTEND_DIR` 路径里，推荐用脚本：

```bash
./custom/build-to-backend.sh standard   # 构建 standard 并复制到 ../dst-management-platform-api/embedFS/dist
./custom/build-to-backend.sh lite       # 构建 lite 并复制到 ../dst-management-platform-api/lite/dist-lite
./custom/build-to-backend.sh all        # 两者都做
```

复制后到后端仓库检查 `git diff` 并单独提交。**不要手改后端 `embedFS/dist/` 或 `lite/dist-lite/` 里带哈希的文件。**

## 本地开发

```bash
pnpm install
pnpm run dev          # 端口 5173；vite.config.js 当前代理目标指向 http://aliyun:80，可按本机后端地址调整
pnpm run dev:lite     # lite 形态
```

前端产物路径与后端仓库的关系：

- standard 构建产物 → 后端 `embedFS/dist/`（`go:embed` 进 `dmp` 二进制）
- lite 构建产物 → 后端 `lite/dist-lite/`（运行时从磁盘读）

定制版升级不要用后端面板里的自更新（官方 Release 覆盖定制内容）；升级 = 同步上游 + 重新构建前端并复制给后端 + 重新编译后端。

## EasyTier Hub 相关前端定制（当前版本的主要改动）

- EasyTier 管理页：设备与五类网络组（管理员、通用、房间、自定义、代理组）管理、批量创建设备、设备/组订阅链接、虚拟网段与接入端口设置；
- 系统监控页大改：容器/宿主机双视角切换、采样频率设置、房间进程汇总；
- 定制声明弹窗（`ReadmeDialog.vue`）：每次打开面板弹出，可选 1/3/7 天本机不打扰（仅存本机）；
- 内置文档弹窗（`DocsDialog.vue`）：经 `open-docs-dialog` 事件打开，文案声明尚未制作完整文档、原文档仅供参考且不以原文档为准；
- 移除云模式登录入口与个人中心云页签；GitHub/页脚/文档等链接指向 QEStudio 与内置文档弹窗。
