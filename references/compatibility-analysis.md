# GSD + OpenClaw 兼容性分析报告

> 分析日期: 2026-03-13 | GSD v1.22.4 | OpenClaw (Kepler-A8)

## 一、GSD 架构分析

GSD 由三层组成：

### Layer 1: gsd-tools.cjs (Node CLI)
- 位置: `~/.claude/get-shit-done/bin/gsd-tools.cjs`
- 功能: init, state, config, find-phase, commit, verify, template
- **OpenClaw 兼容性: 100%** — 直接通过 `exec` 调用 Node 即可

### Layer 2: Workflow Markdown (30+ 个)
- 位置: `~/.claude/get-shit-done/workflows/*.md`
- 功能: 每个 workflow 是一组结构化执行指令
- **OpenClaw 兼容性: 100%** — 读取 + 按步骤执行

### Layer 3: Task() 子代理调度
- Claude Code 原生: `Task(prompt, model)` 直接 spawn 子代理
- OpenClaw 替代: `sessions_spawn(task, mode, model, cwd)`
- **OpenClaw 兼容性: 95%** — 功能等价，但无法精确控制 Claude Code 的 Task 参数

## 二、逐项兼容性评估

| 能力 | Claude Code | OpenClaw | 差异 |
|------|------------|---------|------|
| 文件读写 | ✅ 原生 | ✅ read/write/edit | 无差异 |
| Shell 执行 | ✅ Bash | ✅ exec | 无差异 |
| 子代理 spawn | ✅ Task() | ✅ sessions_spawn | 接口不同，功能等价 |
| 并行子代理 | ✅ 多 Task 同时 | ✅ 多 sessions_spawn | 等价 |
| Git 操作 | ✅ 原生 | ✅ exec(git ...) | 无差异 |
| Web 搜索 | ✅ Brave | ✅ web_search | 无差异 |
| 用户交互 | ✅ stdin/stdout | ✅ Discord 消息 | 异步 vs 同步 |
| `/gsd:` 前缀 | ✅ slash 命令 | ❌ 不支持 | 需手动读 workflow |
| context window | ~200K | ~200K | 相同 |

## 三、核心差异与解决方案

### 差异 1: 无 `/gsd:` 命令前缀
- **影响**: 用户不能直接输入 `/gsd:plan-phase 1`
- **解决**: 用户说 "gsd plan-phase 1" → skill 触发 → 读 workflow → 执行
- **或**: 用户说 "按 GSD 流程规划第一阶段" → 同样触发

### 差异 2: Task() vs sessions_spawn
- **影响**: GSD workflow 中 `Task(prompt)` 语法不能直接执行
- **解决**: 逐一替换为 `sessions_spawn(task=prompt, mode="run", cwd=project_path)`
- **注意**: sessions_spawn 完成后自动通知，无需 poll

### 差异 3: 用户交互模式
- **Claude Code**: 同步对话，用户实时输入
- **OpenClaw**: 异步 Discord 消息
- **影响**: GSD 的 `interactive` 模式需要多轮确认
- **解决**: 用 Discord components (buttons) 实现确认流程

### 差异 4: 模型控制
- **Claude Code**: `Task(model="opus")` 直接指定
- **OpenClaw**: `sessions_spawn(model="opus")` 等价
- **无实际差异**

## 四、推荐使用场景

### 强烈推荐使用 GSD 的场景
1. **新项目初始化** — `new-project` 的结构化问答 + research + roadmap 非常有价值
2. **多阶段大型重构** — phase-based 执行 + 验证确保质量
3. **代码库分析** — `map-codebase` 的 7 维分析比手动审计更全面
4. **里程碑管理** — `.planning/` 文件作为持久化上下文，跨 session 存活

### 不需要 GSD 的场景
1. 单文件 bug 修复（< 30 分钟）
2. 配置变更
3. 数据查询/分析
4. 已有明确修复方案的小任务

## 五、ORATS 项目适用性评估

### 当前状态
- 2 个 repo (orats + orats-dashboard-v2)
- 累计 9 个 ad-hoc 任务 (T-001 ~ T-009)
- 7 个新发现的系统问题
- 无结构化项目管理（仅 `knowledge/orats-dashboard-v2-tasks.md`）

### 建议
1. 对 `orats-dashboard-v2` 执行 `map-codebase` → 生成代码库文档
2. 创建 milestone "v3.1 — System Optimization" 覆盖 7 个审计问题
3. 按 phase 推进：P0 修复 → P1 优化 → P2 新功能
4. 利用 STATE.md 实现跨 session 上下文保持

### 预期收益
- 任务追踪从 ad-hoc markdown → 结构化 `.planning/`
- 每个 phase 有 PLAN → SUMMARY → VERIFICATION 闭环
- STATE.md 自动记录决策和进度，新 session 无需重新理解上下文
