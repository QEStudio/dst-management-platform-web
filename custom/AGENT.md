# AGENT.md（本仓库本地定制专用，优先级低于仓库根目录 AGENTS.md 的代码规范）

> 给后续在本仓库工作的 agent 看的操作手册：**如何在 DMP 前端 fork 上加功能，同时保证上游更新能低冲突同步。**
> 技术栈、目录边界、standard/lite 双形态、ESLint 规则等硬约束以根目录 `AGENTS.md` 为准；本文只补充「本地 fork 的分支、同步与构建交付纪律」。
> 本 fork 的 `README.md` 顶部已说明：本仓库不是 DMP 原仓库前端，是基于上游的第三方定制版前端，面向 Simpfun 容器运行环境；定制代码只落在 `custom` 分支。

## 0. 先读什么（每次任务开始）

1. 根目录 `AGENTS.md`（上游规范：Vue 3 Composition API、无分号、2 空格、`IsLite` 判断、views 注册表、API 分层、`@core`/`@layouts` 边界等）
2. 本文件（本地分支/同步纪律与前后端联动）
3. `./custom/status.sh` 输出（当前分支、落后上游数、本地改动足迹）
4. `git status`、`git log --oneline upstream/master..custom`（确认已有定制，不覆盖他人未提交改动）

## 1. 分支与远端模型（硬约束）

| 名称 | 规则 |
|---|---|
| `upstream` 远端 | 官方原仓库 `miracleEverywhere/dst-management-platform-web`。只 `fetch`，**禁止 push** |
| `origin` 远端 | 本项目的 fork：`https://github.com/QEStudio/dst-management-platform-web.git`。只推送 `custom` 或用户的 feature 分支；禁止向 `upstream` 推送 |
| `master` | 上游纯镜像。**禁止在其上写任何自有代码/提交**，只能 `git merge --ff-only upstream/master` 快进 |
| `custom` | 本地定制的集成分支（已推送 `origin/custom` 并设置跟踪）。所有自有改动最终落在这里；GitHub 仓库默认分支应设为 `custom` |
| `feature/<name>` | 每个新功能从 `custom` 切出，完成后 merge 回 `custom`。一个功能一个分支 |
| `custom-backup-*` | 同步脚本自动生成的备份分支，不要删除，除非用户明确要求 |

如果当前不在 `custom`/`feature/*`（例如在 `master`），先停下切分支，不要在 `master` 上直接改文件。

## 2. 核心原则：让冲突面积最小

判断标准：`git diff --name-status upstream/master...custom` 里 `M`（修改上游已有文件）的文件越少越好，`A`（新增文件）几乎不会冲突。

加功能时按此优先级选落点：

1. **先新增页面与模块**：
   - 新页面放 `src/views/<业务>/Xxx.vue`（注意目录命名，视图注册表按 `src/views/**/*.vue` glob 收录；后端菜单里的 `component` 必须与 `src/views/<component>.vue` 路径一致）
   - 新接口定义放 `src/api/<域>.js`（或现有域文件内新增导出对象）
   - lite 专属页面只能放 `src/views/lite/**`（`views.lite.js` 白名单 glob），接口统一放 `src/api/lite.js`
2. **复用共享组件/布局**：
   - 通用组件放 `src/components/`
   - 需要适配 lite 时在共享组件里加 `IsLite` 分支，不要复制组件或另建 lite 布局
   - 不要从 `src/@core/` 导入 `src/@layouts/`（ESLint 强制）
3. **接线点才改老文件**，且只加小段：
   - `src/config/index.js`（仅新常量/版本必要时）
   - `src/languages/lang-zh.js`、`src/languages/lang-en.js`（新词条，zh/en 同步；lite 不往语言包加 lite 专用键）
   - 现有页面/API 文件按功能必要最小改动；不要顺手重构整文件、不要批量格式化
4. **不要改**：
   - `dist/`、`dist-lite/`（构建产物，已被 `.gitignore` 忽略）
   - 后端仓库的 `embedFS/dist/`、`lite/dist-lite/` 内带哈希文件（只能通过构建整体替换，且在后端仓库单独提交）
   - `pnpm-lock.yaml`（除非确有必要升级依赖并执行 `pnpm install` 后审查差异）
   - `auto-imports.d.ts`、`components.d.ts` 等生成物除非构建自动更新且确需提交
   - 不要把 `node_modules/`、本地日志、密钥、`.env` 提交进仓库

## 3. 加一个新功能的标准流程

```bash
git switch custom && git pull --ff-only origin custom
git switch -c feature/<name>
```

1. **先确认后端契约**：查看本地后端仓库 `../dst-management-platform-api` 对应 `app/<模块>/router.go`、handler 与 `i18n` 文案；确定接口路径、方法、字段名、错误码、菜单 `component` 路径。
2. **标准版页面**：在 `src/views/...` 新建/修改 Vue 页面（`<script setup>`、Composition API、无分号、2 空格、`ri` 图标）。
3. **API**：在 `src/api/` 新增接口定义，使用共享 `src/utils/axios.js`（它已处理 `/api/v3`、`X-DMP-TOKEN`、`X-I18n-Lang`、420 跳登录、非 200 报错提示）。
4. **文案**：新文案加进 `src/languages/lang-zh.js` / `lang-en.js`（如果页面用 i18n）。
5. **lite 决策（每次显式判断并写入交付说明）**：
   - 需求涉及单房间核心流程（登录、房间、世界/地面/洞穴、模组、日志、命令）时，评估是否同步修改 `src/views/lite/**` + `src/api/lite.js`；
   - lite 页面文案直接写中文，不依赖 `t()`；共享组件适配用 `IsLite`；
   - 与 lite 无关的功能不要硬塞进 lite。
6. **验证**：见第 6 节 → 通过后 merge 回 `custom`：

```bash
git switch custom && git merge --no-ff feature/<name>
```

### 与后端联调/交付构建产物

本仓库只保存前端源码；后端仓库的 `embedFS/dist/`（standard）与 `lite/dist-lite/`（lite）需要前端构建后整体替换。两种形态产物不要混用。

```bash
# 只构建并复制到本地后端仓库（默认 ../dst-management-platform-api）
./custom/build-to-backend.sh standard   # -> 后端 embedFS/dist
./custom/build-to-backend.sh lite       # -> 后端 lite/dist-lite
./custom/build-to-backend.sh all        # 两者都做
```

说明：后端 `Makefile` 的 `FRONTEND_DIR` 是上游作者本机路径，默认不是本机路径；不要为了改路径去污染上游 Makefile，用本脚本或命令行 `make -C ../dst-management-platform-api FRONTEND_DIR=$(pwd) copy-frontend`。复制后到后端仓库检查 `git diff`，前端产物在后端仓库单独成一个提交（不要和前端源码提交混在一起）。

## 4. 同步上游更新的标准流程

```bash
git switch custom
./custom/status.sh                          # 体检：落后数 + 本地足迹
./custom/sync-upstream.sh --dry-run         # 预演：只看上游改了哪些文件
./custom/sync-upstream.sh --check           # 正式：快进 master → 同步 custom（auto：已跟踪远端则 merge）
```

脚本行为：fetch upstream → `master` 仅 `--ff-only` 到 `upstream/master` → 建 `custom-backup-<时间>` → `custom` 同步到新 `master`。默认 `--mode=auto`：`custom` 已配置远端跟踪（本仓库已推送 origin/custom）时自动 merge，避免改写已推送历史；仅本地未推送时才 rebase。`--push` 只在确认 `origin` 是用户 fork 时才用。`--check` 只读跑 eslint（node_modules 存在时）。

冲突处理：

- 先 `git status` 看冲突文件，通常只发生在 `src/views/...`、`src/api/...`、`src/languages/...` 等我们改过的上游文件——逐个判断保留上游修正还是本地定制，不要无脑 `--ours/--theirs` 整文件覆盖。
- 解决后 `git add`，按当前模式继续：merge 用 `git merge --continue`，rebase 用 `git rebase --continue`。
- 放弃本次同步：merge 用 `git merge --abort`，rebase 用 `git rebase --abort`；任何情况下不要删除备份分支、不要 `reset --hard` 丢定制。

同步后必做：如代码受影响，重新 `pnpm run build` / `pnpm run build:lite` 验证；如果后端嵌入了前端产物，记得重新构建并复制（第 3 节）。

## 5. 提交纪律

- 标题前缀：`feat(<module>):` / `fix(<module>):` / `chore(custom):`，正文写清影响的页面/API/上游接线点
- 一个提交一个主题；不要混入无关格式化或批量重排
- 改动文件后按仓库配置跑 ESLint（见第 6 节）；不要在 `custom` 分支提交 `dist/`、`dist-lite/`、`node_modules`
- 未经用户明确要求：不创建 tag、不发布、不推送远端、不改后端代码（跨仓库改动要分别在后端仓库提交）

## 6. 验证要求（最小充分）

| 改动范围 | 必跑 |
|---|---|
| 任意 `.vue`/`.js`/`.ts` | `pnpm exec eslint <改动文件>`（或仓库 `pnpm run lint`，注意它会自动修复全仓文件，可能带来无关改动） |
| 标准版页面/配置 | `pnpm run build`（产物 `dist/`，已忽略） |
| lite 相关 | `pnpm run build:lite`（产物 `dist-lite/`，必须用 `:lite` 命令） |
| 需要后端联动 | `./custom/build-to-backend.sh standard\|lite\|all` 后到后端仓库检查 diff、构建后端 |
| 仅文档/脚本 | `bash -n custom/*.sh` + `./custom/status.sh` |

- 项目没有测试套件，不要为普通改动新增测试依赖/测试脚本。
- 交付时简要列出：改了什么、用哪个分支、跑了哪些验证、哪些未验证及原因。

## 7. 场景速查

| 情况 | 做法 |
|---|---|
| 给现有页面加控件/字段 | `feature/<name>`：改对应 `src/views/**` + `src/api/...` + 语言包；检查是否需要 lite 适配 |
| 加一个全新页面 | 新建 `src/views/<业务>/Xxx.vue` + `src/api/xxx.js`，让后端菜单 `component` 指向正确路径 |
| 改主题/布局/通用组件 | 注意 `@core`/`@layouts` 导入边界和 lite 共享；改动尽量小 |
| 改 lite 页面 | 只动 `src/views/lite/**`、`src/api/lite.js`、共享组件的 `IsLite` 分支；用 `pnpm run build:lite` 验证 |
| 上游已实现本地功能 | 同步时冲突处优先保留上游实现，删除本地重复提交 |
| 用户要推送 fork | 确认在 `custom` 或 feature 分支后 `git push origin <分支>`；`master` 不推、不往 `upstream` 推任何东西 |
