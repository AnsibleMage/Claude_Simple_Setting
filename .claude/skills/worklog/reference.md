# Worklog Skill — Reference

Supporting document for SKILL.md. Contains the detailed classification matrix, signal dictionaries, path detection algorithm, and frontmatter specification. Read this document when the main SKILL.md judgment is ambiguous.

## Table of Contents

1. [Detailed Matrix for the 3 Log Types](#1-detailed-matrix-for-the-3-log-types)
2. [Layer 1: File Signals Dictionary](#2-layer-1-file-signals-dictionary)
3. [Layer 2: Tool Signals Dictionary](#3-layer-2-tool-signals-dictionary)
4. [Layer 3: Prompt Intent Keyword Dictionary](#4-layer-3-prompt-intent-keyword-dictionary)
5. [Path Detection Algorithm](#5-path-detection-algorithm)
6. [Filename Decision Matrix](#6-filename-decision-matrix)
7. [Frontmatter Specification](#7-frontmatter-specification)
8. [Append Algorithm for Existing Logs](#8-append-algorithm-for-existing-logs)

---

## 1. Detailed Matrix for the 3 Log Types

### 1.1 docwork-log — Document Work Log

**Reason for existence**: Documentation, research, analysis, and planning work has a clear 1:1 relationship between "prompt → artifact," and the flow of the conversation itself (user feedback, redesign requests) is part of the deliverable. Fixing the timeline at the prompt level makes context restoration easy in the next session.

**Typical examples**:
- Creating new md documents (screen design specs, planning drafts, analysis reports, policy data)
- Research collection and synthesis (ResearchChain execution)
- Restructuring existing documents (rewriting sections, applying templates)
- Meeting note organization, requirements organization, requirement validation
- Obsidian vault organization (/process, /research, /draft)
- Architecture documentation, sequence diagram creation

**Recording unit**: `## 프롬프트 #N`
**Recording focus**: **What was built, how, and why** in this prompt (decisions and rationale)
**Next-session restoration**: Reading prompts #1 onward in order reconstructs the project decision history

### 1.2 debug-log — Debug Log

**Reason for existence**: Each bug is material for "not making the same mistake twice." Fixing "what was wrong, why it was wrong, how it was fixed, and how to avoid recurrence" is what turns it into a learning asset. Mixing with the development flow (dev-log) dilutes this learning value.

**Typical examples**:
- Test failure → cause analysis → fix → re-pass
- Addressing Critical findings from the 3-reviewer (logic/security/edge-case) set
- Reproducing production errors → debugging → hotfix
- Traceback analysis → root cause discovery → fix
- LLM response parsing errors, API response type mismatches
- Memory leaks, unclosed file handles, boundary condition failures

**Recording unit**: `### BUG-NNN` (global sequence, regardless of Phase)
**Recording focus**: **"Why"** — cause and lesson
**6 required fields**: symptom / cause / impact scope / fix (code before/after) / verification / lesson
**Phase classification**: Grouped under `## Phase N: Name` (Phase numbers aligned with dev-log Phases)

### 1.3 dev-log — Development Log

**Reason for existence**: Development is a repetition of the TDD cycle (🔴 Red → 🟢 Green → 🔄 Refactor). The **chronological flow** of each cycle (which files were made, which commands were run, which test results were obtained) reveals the progress of development itself. Fixing the Phase completion gate (✅) is also this log's role.

**Typical examples**:
- TDD Red: writing failing tests (tests/test_XXX.py)
- TDD Green: passing via minimum implementation (src/XXX.py)
- TDD Refactor: cleaning up code while keeping tests green
- Passing Phase completion gates (all tests passing, 3-Reviewer verification, coverage met)
- Environment setup (package installation, folder creation, .env setup)
- Session-end summary (file tree, module list, test statistics)
- Adding new features, refactoring, performance optimization

**Recording unit**: `## Phase N: Name` > `### N-M. Sub-step`
**Recording focus**: **Chronological execution flow** — what was done, when, and what the result was
**Emoji system**:
- 🔴 Red — writing failing test
- 🟢 Green — passing via minimum implementation
- 🔄 Refactor — improving while keeping green
- ✅ Done / ⚠️ Partial / ❌ Failed
**Bug detail delegation**: Delegate to debug-log; here leave only a mini-table (1-line summary) + `[[디버깅로그#BUG-NNN]]` link

### 1.4 Division of Roles Across the 3 Types

| Perspective | docwork | debug | dev |
|------|---------|-------|-----|
| **Target** | Documents, research, analysis | Bugs, errors, reviewer findings | Code, tests, environment |
| **Unit** | Prompt | Bug (global number) | Phase > sub-step |
| **Focus** | Decisions and rationale | Cause and lesson | Chronological execution |
| **Recording timing** | At prompt end | After bug resolution | After step completion |
| **Reference direction** | Self-contained | Back-linked from dev-log | Linked to debug-log |

### 1.5 All 3 Types Can Coexist in a Single Project

All 3 log types may exist in a single project. For example, a development-centric project may use `05_dev-log.md` + `06_debug-log.md`, and if documentation work is also ongoing, add `07_docwork-log.md`. There's no requirement to create all 3; create them one by one as needed for the turn's nature.

When starting a new project, decide which logs to make based on the current turn's character — **create them one at a time as needed**. No need to create all three up front.

---

## 2. Layer 1: File Signals Dictionary

### 2.1 Type Mapping by Extension

| Extension | Main Type | Notes |
|-------|---------|------|
| `.md` | docwork | Even edits to CLAUDE.md count as docwork |
| `.mdx` | docwork | |
| `.txt` | docwork | |
| `.pdf` | docwork | Creation/processing (pdf skill) |
| `.docx`, `.doc` | docwork | |
| `.pptx`, `.ppt` | docwork | |
| `.xlsx`, `.xls`, `.csv` | docwork | Data analysis artifacts |
| `.hwpx`, `.hwp` | docwork | Hangul documents |
| `.py` | dev / debug | New = dev, error fix = debug |
| `.js`, `.ts`, `.jsx`, `.tsx` | dev / debug | |
| `.java`, `.jsp`, `.kt` | dev / debug | |
| `.go`, `.rs`, `.cpp`, `.c` | dev / debug | |
| `.sql`, `.ddl` | dev / debug | Schema changes |
| `.html`, `.css`, `.scss` | dev | But mockup/wireframe purposes = docwork |
| `.json`, `.yaml`, `.toml` | dev | Configuration |
| `.sh`, `.ps1`, `.bat` | dev | Scripts |
| `.env`, `.env.local` | dev | Environment setup |
| Test files (`test_*`, `*_test`, `*.spec.*`) | dev | TDD Red step |

### 2.2 File Path Patterns

| Path Pattern | Type |
|---------|------|
| `docs/`, `doc/`, `documents/` | docwork (creation/edit) |
| `src/`, `lib/`, `app/` | dev (default) / debug (error fix) |
| `tests/`, `test/`, `__tests__/` | dev (new) / debug (failure fix) |
| `worklog/`, `logs/` | The logs themselves — managed by this skill |
| `.claude/`, `.cursor/` | dev (config) or docwork (guideline docs) |
| `migrations/`, `db/migrations/` | dev |
| `화면설계/`, `기획/`, `분석/` | docwork |
| `maintenance/{YYYYMMDD}_{작업명}/` or similar short-term maintenance folders | docwork (fixed-filename convention, e.g., `01_worklog.md`) |

### 2.3 Context-Dependent Cases

The same `.py` file behaves differently depending on context:

- `src/foo.py` newly written → **dev**
- `src/foo.py` edited + "found the cause after a test failure" → **debug**
- `src/foo.py` edited + "adding a new feature" → **dev**
- `src/foo.py` edited + "addressing logic-reviewer Critical" → **debug**
- `src/foo.py` edited + "refactoring (tests still pass)" → **dev**

Judgment key = **motivation for the edit**. "Why was this file touched?"

---

## 3. Layer 2: Tool Signals Dictionary

### 3.1 Default Log Type by Chain

| Chain | Default Type | Reason |
|------|---------|------|
| SystemDesignChain (A) | docwork | Architecture design document focus |
| AutomationChain (B) | dev | MCP/script development |
| GameDevChain (C) | dev | Roblox + Web development |
| DevChain (D) | dev | TDD general development |
| ResearchChain (E) | docwork | Research reports |
| DocChain+ (F) | docwork | Delegates to document generation skills |
| WebDevChain+ (G) | dev | Frontend + tests |
| MetaThinkChain (H) | docwork | Deep-thinking result documents |
| HotfixChain (J) | debug | Emergency bug fixes |
| VaultOrganizeChain (K) | docwork | Obsidian organization |

### 3.2 Signal Strength by Agent

| Agent | Signal | Type |
|---------|-------|------|
| requirements_analyst | Requirements analysis | docwork (analysis artifact) / dev (part of code dev) |
| system_architect | Architecture design | docwork (design doc) |
| code_developer | TDD development | dev |
| logic-reviewer | Logic review | debug (when addressing Critical) |
| security-reviewer | Security review | debug (when addressing Critical) |
| edge-case-reviewer | Edge-case review | debug (when addressing Critical) |
| insight_explorer | Pattern discovery | docwork |
| multidimensional_analyst | Multi-dimensional analysis | docwork |
| connection_creator | Connections / metaphors | docwork |
| problem_reframer | Perspective shift | docwork |
| solution_innovator | Innovative solutions | docwork |
| insight_amplifier | Why/What-if deepening | docwork |
| integrated_sage | Integrated judgment | docwork |
| complexity_resolver | Complexity decomposition | debug (HotfixChain) |
| plan-verifier | Senior review | docwork (plan verification result) |
| meeting-note-wizard | Meeting note creation | docwork |
| doc-indexer | Folder indexing | docwork |
| link-doctor | Bi-directional linking | docwork |
| knowledge-mapper | Knowledge map | docwork |

### 3.3 Signal Strength by Skill

| Skill | Type |
|-----|------|
| `/process` | docwork (processing external sources) |
| `/research` | docwork (collection / synthesis) |
| `/draft` | docwork (co-authoring) |
| `/fleeting` | docwork (scratch notes) |
| `/literature` | docwork (citation cards) |
| `/permanent-note` | docwork |
| `/folder-note`, `/vault-index`, `/vault-query`, `/vault-lint` | docwork |
| `/docx`, `/pdf`, `/pptx`, `/xlsx` | docwork |
| `/tdd-fix` | debug (partial fix) / dev (new feature) |
| `/plan-review` | docwork (plan verification) |
| `/commit-push` | dev (code commit) |
| `/pr-review`, `/project-review` | docwork (review reports) |
| `/claude-api` | dev |
| `/mcp-builder` | dev |
| `/frontend-design`, `/wireframe`, `/section-redesign` | dev (mockup) / docwork (design spec) |

### 3.4 Bash Command Signals

| Command Pattern | Type |
|---------|------|
| `pytest`, `npm test`, `go test`, `cargo test` | Pass = dev / Fail = debug |
| `python -m pip install`, `npm install` | dev (environment setup) |
| `mkdir`, `touch` | dev or docwork (context-dependent) |
| `mv`, `cp` (inbox → project) | docwork (/process flow) |
| `git commit`, `git push` | dev |
| `grep`, `find` (exploration) | Context-dependent |
| `docker`, `docker-compose up` | dev (environment) / debug (problem diagnosis) |
| Run → traceback → cause identified | debug |

---

## 4. Layer 3: Prompt Intent Keyword Dictionary

### 4.1 docwork-Triggering Keywords (Korean)

**Creation intent**:
"만들어줘" · "작성해줘" · "생성해줘" · "써줘" · "초안 잡아줘"

**Organizing intent**:
"정리해줘" · "정돈해줘" · "구조화" · "재작성" · "재구성" · "다시 써줘" · "깔끔하게" · "체계적으로"

**Analysis intent**:
"분석해줘" · "분석해달라" · "파악해줘" · "이거 뭐야" · "어떻게 돼 있어" · "구조 봐줘"

**Research intent**:
"리서치" · "조사해줘" · "찾아봐" · "알아봐" · "자료 모아" · "서치" · "검색해서"

**Document intent**:
"문서" · "문서화" · "md 파일" · "보고서" · "기획안" · "정책" · "가이드" · "명세서" · "설계서" · "분석서"

**Obsidian / vault**:
"볼트" · "인박스" · "폴더" · "프로젝트" · "지식" · "노트" · "링크" · "인덱스"

### 4.2 dev-Triggering Keywords (Korean)

**Implementation intent**:
"구현" · "개발" · "만들어줘" (in code context) · "코딩" · "코드 작성"

**Feature intent**:
"기능" · "기능 추가" · "신규 기능" · "모듈" · "API" · "엔드포인트" · "라우트" · "핸들러"

**TDD intent**:
"테스트" · "TDD" · "단위 테스트" · "통합 테스트" · "pytest" · "jest" · "spec" · "테스트 작성"

**Phase intent**:
"Phase 1" · "Phase 2" · "단계" · "마일스톤" · "스프린트" · "iteration"

**Refactor intent**:
"리팩토링" · "refactor" · "정리" (in code context) · "구조 개선" · "클린업"

**Environment intent**:
"환경 설정" · "setup" · "install" · "패키지" · "라이브러리" · "의존성" · "requirements"

### 4.3 debug-Triggering Keywords (Korean)

**Direct bug mentions**:
"에러" · "오류" · "버그" · "bug" · "error" · "크래시" · "크래쉬" · "예외" · "exception" · "깨졌어" · "망가졌어"

**Non-functioning**:
"안 돼" · "안돼" · "동작 안 해" · "작동 안 해" · "실행 안 해" · "왜 안 되지" · "안 되네" · "멈춤" · "무한 루프" · "느려"

**Cause investigation**:
"왜 그래" · "왜 이래" · "뭐가 문제" · "원인" · "디버그" · "디버깅" · "traceback" · "stack trace" · "로그 봐줘"

**Fix requests**:
"고쳐줘" · "고쳐" · "수정해줘" · "fix" · "해결" · "해결해줘" · "잡아줘"

**Reviewer integration**:
"리뷰어" · "critical" · "보안" · "security" · "엣지케이스" · "edge case" · "경계값"

**Test failures**:
"테스트 실패" · "failed" · "red" · "빨간불" · "죽어" · "튕겨"

### 4.4 Keyword Priority

When a single prompt contains keywords for multiple types:

1. **debug > dev > docwork** — debug keywords ("에러"/"안 돼"/"고쳐") always take top priority
2. **If Layer 1/2 is clear, Layer 3 is auxiliary** — "에러 분석 보고서 만들어줘" is docwork because the File Signal (`.md`) supports docwork
3. **Verb-centric** — "에러 고쳐" is a stronger debug signal than "문서 에러"

---

## 5. Path Detection Algorithm

### 5.1 Detection Priority

```
1. User-specified path (e.g., "save it here" in conversation)
    ↓ none
2. Walk upward from the current target file's path
   ├─ CLAUDE.md present → that folder is the project root
   ├─ package.json, pyproject.toml, Cargo.toml, build.gradle → that folder
   ├─ .git/ → that folder
   └─ If Obsidian vault, the project category folder (e.g., `projects/<name>/`)
    ↓ none
3. Treat the current working folder (cwd) as the root
```

### 5.2 Special Path Rules (Examples by Environment)

Once the project root is determined, the save location depends on one of the following 3 types. **Below are common directory pattern examples**; adapt the actual paths to the user's environment.

**Development project (code-centric)**:
- Save under the project root's `docs/`, `doc/`, or `logs/`
- If an existing pattern exists (e.g., numbered prefixes like `05_dev-log.md`, `06_debug-log.md`), follow it as-is

**Knowledge base / vault (document-centric)**:
- If a sub-project folder exists, save inside it (e.g., `projects/<name>/worklog/`)
- If there's a short-term maintenance folder (e.g., `maintenance/{YYYYMMDD}_{작업명}/`), save inside it with a fixed filename (`01_worklog.md`)

**General folder**:
- Create a `worklog/` folder at the project root, or follow the existing filename convention (e.g., `99_worklog.md`)

### 5.3 When Path Detection Fails

Complete detection failure is extremely rare. In that case:
- **Do not ask** the user "where should I save this?"; treat the current cwd as the root and create with the default name (`docwork-log.md`).

---

## 6. Filename Decision Matrix

### 6.1 Existing-Pattern-First Principle

Before creating a new log file, **always inspect 2–3 existing files in that folder**. If a pattern exists, follow it. Filename conventions vary per user and per project, so respecting the existing convention — rather than enforcing a uniform rule — lowers maintenance cost.

### 6.2 Response Examples by Pattern

| Existing Folder Pattern | Interpretation | New Log Filename |
|---------------|------|-------------|
| `99_worklog.md`, `01_*.md`, `02_*.md` (numeric prefix + other numbers) | Append to existing file | append to `99_worklog.md` |
| `05_dev-log.md`, `06_debug-log.md` (consecutive numbering + mixed Korean/English) | Increment number | new `07_docwork-log.md` |
| `01_worklog.md`, `02_작업계획서.md`, `03_결과보고서.md` (fixed scheme) | Fixed numbering scheme | keep `01_worklog.md` |
| `<topic>_*.md` (topic prefix, e.g., `design_*.md`) | Topic prefix | `<topic>_worklog.md` or `01_<topic>_worklog.md` |
| No pattern (empty folder) | Use default | `docwork-log.md` / `debug-log.md` / `dev-log.md` |

### 6.3 Defaults (When No Pattern Exists)

- docwork-log → `docwork-log.md`
- debug-log → `debug-log.md`
- dev-log → `dev-log.md`

English filenames are used as defaults. Template files are also in English, so consistency is easy to maintain.

### 6.4 Numeric Prefix Rules

If existing files have `NN_` numeric prefixes:
- Assign new file number as max + 1
- Numbers under 10 use 2 digits (`05_`, `06_`), 10–99 use 2 digits, 100+ use 3 digits
- Exception: `99_` conventionally means "last / misc." Avoid `99_` for new numbers; use another.

---

## 7. Frontmatter Specification

### 7.1 Common Required Fields

```yaml
---
title: "[ProjectName] — [Log Type]"
version: "1.0.0"
created: "YYYY-MM-DD"
updated: "YYYY-MM-DD"
tags: [project-tag, log-type-tag, additional-tag]
status: draft | in-progress | completed
type: docwork-log | debug-log | dev-log
---
```

### 7.2 Field Rules

| Field | Rule |
|------|------|
| `title` | Project name + " — " + log type. e.g., `"MyProject — 문서 작업 로그"` |
| `version` | Semantic versioning. Start at `1.0.0`. Bump minor on major rewrites (`1.1.0`) |
| `created` | Initial log file creation date. Immutable thereafter |
| `updated` | **Must be updated on every append**. Commonly forgotten |
| `tags` | Minimum 3: project name, log type (`docwork-log`), and at least one topic tag |
| `status` | `in-progress` by default. `completed` when the project is done |
| `type` | Exactly one of the 3 types |

### 7.3 Fields to Update on Each Append

1. `updated` → today's date
2. `Next Session Handoff > last action` → the prompt number just recorded
3. (Optional) `version` → bump only on major milestones

---

## 8. Append Algorithm for Existing Logs

### 8.1 Number-Increment Detection

```
1. Read the file
2. For docwork-log, find the last "## 프롬프트 #NN" number
   For debug-log, find the last "### BUG-NNN" number
   For dev-log, find the last "### N-M." sub-step number
3. New number = last number + 1
4. Gaps allowed; no backtracking
```

Practical tip: Use Grep `"^## 프롬프트 #\d+"` or `"^### BUG-\d+"` for quick extraction.

### 8.2 Insertion Position

```
Correct position: immediately after the last item section, above the "---" divider,
                  or immediately above the "## 관련 문서" / "## Release Notes" section
```

Insert the new entry before the "관련 문서" / "통계 요약" / "Release Notes" blocks that follow the `---` divider. Never append at the very end of the document (it breaks the structure).

### 8.3 Edit Usage Pattern

**Recommended: use the existing last entry + divider as `old_string`, and paste the new entry after it**

```
old_string:
## 프롬프트 #5

- **Input**: "..."
...
- **Execution stats**: ...

---

new_string:
## 프롬프트 #5

- **Input**: "..."
...
- **Execution stats**: ...

---

## 프롬프트 #6

- **Input**: "..."
...
- **Execution stats**: ...

---
```

This approach inserts without damaging existing content. Apply once with `replace_all: false`.

### 8.4 Updating the `updated` Frontmatter Field

```
old_string: updated: "2026-04-13"
new_string: updated: "2026-04-14"
```

One additional Edit per append.

### 8.5 "Next Session Handoff" Update (Optional)

Unless it's a major milestone, there's no need to update every time. Updating roughly every 5–10 prompts, or once at session end, is sufficient.

---

## 9. Academic / Theoretical Background (Nice-to-Know)

### 9.1 Principle Behind the 3-Way Division

In software engineering, dividing logs is a direct application of **Separation of Concerns**:

- **docwork** = WHAT-centric (what was built and why)
- **dev** = WHEN-centric (what was run, when — chronological)
- **debug** = WHY-centric (why it went wrong and how it was fixed — causation)

Each assumes a different reader and a different moment:
- docwork reader = future self restoring decisions
- dev reader = current self / scrum master checking progress
- debug reader = teammate / senior avoiding the same mistake

### 9.2 Relation to Zettelkasten

Since the Obsidian vault is a Zettelkasten × Karpathy hybrid, the 3-way logs follow Zettelkasten principles:
- **Atomicity**: one record = one event (prompt 1 = section 1, bug 1 = BUG-NNN 1)
- **Connectivity**: cross-references (`[[디버깅로그#BUG-NNN]]`) link them together
- **Context preservation**: no truncation of the original prompt = preserves source context

### 9.3 TDD Cycle and dev-log

Kent Beck's 3 TDD stages (Red → Green → Refactor) map directly to dev-log emojis (🔴 🟢 🔄). This isn't mere decoration but a **state machine that visually reveals the current cycle's status**. Moving to the next step without going from 🔴 to 🟢 is technical debt.

---

**Last updated**: 2026-04-14
