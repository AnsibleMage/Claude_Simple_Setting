# Claude Code Component Catalog

> Claude Code에서 사용되는 모든 구성 요소를 분류하고 정리한 종합 카탈로그
> 최종 업데이트: 2026-04-25 | 기준: `C:\Users\name\.claude\` (Windows, 경량 리셋 후 상태)

---

## 목차

1. [빌트인 서브에이전트 (Built-in Subagents)](#1-빌트인-서브에이전트)
2. [커스텀 서브에이전트 (Custom Subagents)](#2-커스텀-서브에이전트)
3. [빌트인 스킬 (Built-in / Plugin Skills)](#3-빌트인-스킬)
4. [커스텀 스킬 (Custom Skills)](#4-커스텀-스킬)
5. [룰 파일 (Rules)](#5-룰-파일)
6. [템플릿 (Templates)](#6-템플릿)
7. [Hook 시스템 (Hooks)](#7-hook-시스템)
8. [MCP 서버 (MCP Servers)](#8-mcp-서버)
9. [설정 (Settings)](#9-설정)
10. [백업 (Backup)](#10-백업)
11. [기능별 빠른 참조 (Quick Reference)](#11-기능별-빠른-참조)

---

## 1. 빌트인 서브에이전트

> Anthropic 공식 제공. Claude Code에 기본 내장.

| # | 서브에이전트 | 기본 모델 | 용도 | 저자 |
|---|------------|----------|------|------|
| 1 | `Explore` | Sonnet/Opus | 코드베이스 탐색·파일 검색 (읽기 전용) | Anthropic |
| 2 | `Plan` | Sonnet/Opus | Plan 모드 리서치 (읽기 전용) | Anthropic |
| 3 | `general-purpose` | Sonnet/Opus | 범용 멀티스텝 작업 처리 | Anthropic |
| 4 | `claude-code-guide` | Sonnet | Claude Code/Agent SDK/API 질의 응답 | Anthropic |
| 5 | `statusline-setup` | Sonnet | 상태라인 설정 보조 | Anthropic |

**특징**: 부모 권한 상속, 컨텍스트 격리, 도구 접근 제한 가능.

---

## 2. 커스텀 서브에이전트

> 위치: `~/.claude/agents/`. 총 **14개**.

### 2-1. Cognitive Agents (인지 에이전트) — 10종

| # | 서브에이전트 | `subagent_type` | 용도 | 저자 |
|---|------------|-----------------|------|------|
| 1 | Insight Explorer | `insight-explorer` | 패턴 인식, 숨겨진 관계 발견 | 앤 (커스텀) |
| 2 | Multidimensional Analyst | `multidimensional-analyst` | 5차원 다면 분석 (시간/공간/추상화/인과/규모) | 앤 (커스텀) |
| 3 | Connection Creator | `connection-creator` | 개념 간 창의적 연결·메타포 구축 | 앤 (커스텀) |
| 4 | Problem Reframer | `problem-reframer` | 문제 재정의·관점 전환 | 앤 (커스텀) |
| 5 | Solution Innovator | `solution-innovator` | 혁신 솔루션 생성, 크로스 도메인 | 앤 (커스텀) |
| 6 | Insight Amplifier | `insight-amplifier` | Why/What-If 반복으로 인사이트 심화 | 앤 (커스텀) |
| 7 | Learning Evolver | `learning-evolver` | 학습 전략·지식 격차 식별 | 앤 (커스텀) |
| 8 | Complexity Resolver | `complexity-resolver` | 복잡 시스템 분해 (3–7 컴포넌트/레벨) | 앤 (커스텀) |
| 9 | Balanced Judge | `balanced-judge` | 의사결정·체계 분석 + 패턴 판단 | 앤 (커스텀) |
| 10 | Integrated Sage | `integrated-sage` | 종합 지혜·윤리·최종 판단 | 앤 (커스텀) |

### 2-2. Review Agents (리뷰 에이전트) — 3종

| # | 서브에이전트 | `subagent_type` | 용도 | 저자 |
|---|------------|-----------------|------|------|
| 11 | Edge Case Reviewer | `edge-case-reviewer` | 엣지 케이스 전문 (널, 빈 배열, 동시성, 대용량) | 앤 (커스텀) |
| 12 | Logic Reviewer | `logic-reviewer` | 논리 정합성 (변수 흐름, 조건, 반환, 타입) | 앤 (커스텀) |
| 13 | Security Reviewer | `security-reviewer` | 보안 취약점 (OWASP Top 10, 인증/인가, 민감 데이터) | 앤 (커스텀) |

### 2-3. Plan Verification Agent — 1종

| # | 서브에이전트 | `subagent_type` | 용도 | 저자 |
|---|------------|-----------------|------|------|
| 14 | Plan Verifier | `plan-verifier` | 10년차 시니어 엔지니어 관점 독립 플랜 검증 | 앤 (커스텀) |

**커스텀 에이전트 총계: 14개** (인지 10 + 리뷰 3 + 플랜 1)

> 📝 **제외/미이전**: Role Agents (requirements_analyst, system_architect, code_developer, quality_reviewer), Management (quality_manager, context_manager), Utility (memory_report_generator, meeting_note_wizard, session_memo_writer, project_dashboard, worklog_analyzer), Eval (comparator, eval_analyzer, grader), Vault (doc_indexer, link_doctor, knowledge_mapper) — 경량 리셋 시 제외됨. 필요 시 백업에서 선별 재이전 가능.

---

## 3. 빌트인 스킬

> Anthropic 공식 내장 또는 플러그인 스킬. `/<name>` 으로 호출.

### 3-1. 기본 내장

| 스킬 | 호출 | 용도 |
|------|------|------|
| init | `/init` | 새 CLAUDE.md 초기화 |
| review | `/review` | PR 리뷰 |
| security-review | `/security-review` | 변경 사항 보안 리뷰 |

### 3-2. 플러그인 스킬 (활성 세션 기준)

> 현재 세션에서 로드된 플러그인. `~/.claude/plugins/`가 없어 플러그인은 세션 런타임에만 활성.

- **anthropic-skills**: `schedule`, `pencil-image-to-prompt`, `setup-cowork`, `pptx`, `skill-creator`, `xlsx`, `pdf`, `docx`, `consolidate-memory`
- **engineering**: `architecture`, `incident-response`, `debug`, `tech-debt`, `deploy-checklist`, `system-design`, `code-review`, `documentation`, `standup`, `testing-strategy`
- **product-management**: `brainstorm`, `metrics-review`, `roadmap-update`, `product-brainstorming`, `sprint-planning`, `competitive-brief`, `synthesize-research`, `stakeholder-update`, `write-spec`
- **design**: `ux-copy`, `accessibility-review`, `design-system`, `design-critique`, `design-handoff`, `user-research`, `research-synthesis`
- **data**: `data-visualization`, `write-query`, `validate-data`, `data-context-extractor`, `statistical-analysis`, `create-viz`, `build-dashboard`, `explore-data`, `sql-queries`, `analyze`
- **slack-by-salesforce**: `channel-digest`, `draft-announcement`, `find-discussions`, `standup`, `summarize-channel`, `slack-search`, `slack-messaging`
- **productivity**: `start`, `update`, `memory-management`, `task-management`
- **cowork-plugin-management**: `create-cowork-plugin`, `cowork-plugin-customizer`
- **claude-api**, **update-config**, **keybindings-help**, **simplify**, **less-permission-prompts**, **loop**, **schedule** (루트)

---

## 4. 커스텀 스킬

> 위치: `~/.claude/skills/`. 총 **15개**.

### 4-1. 자작 스킬 — 4종

| # | 스킬 | 호출 | 용도 | 저자 |
|---|------|------|------|------|
| 1 | worklog | `/worklog` | 수동 호출형 작업로그 — 4-Layer 분석으로 3종 로그(docwork/debug/dev) 자동 선택 기록 | 앤 (커스텀) |
| 2 | meeting-minutes-merge | `/meeting-minutes-merge` | 녹음전 메모 + 녹음대본 병합 → 구조화 회의록 (7-Phase) | 앤 (커스텀) |
| 3 | tdd-fix | `/tdd-fix` | eGovFrame/Java/JSP 유지보수 최소 수정 TDD (Surgical) | 앤 (커스텀) |
| 4 | translation-specialist | `/translation-specialist` | 문맥 기반 4-Layer 번역 전략 자동 선택 (Nida FE / ISO 17100 / ASD-STE100) | 앤 (커스텀) |

### 4-2. Anthropic 공식 스킬 (로컬 설치본) — 5종

| # | 스킬 | 호출 | 용도 | 저자 |
|---|------|------|------|------|
| 5 | docx | `/docx` | Word 문서(.docx) 생성·편집·추출 | Anthropic |
| 6 | pdf | `/pdf` | PDF 읽기·병합·분할·회전·워터마크·OCR | Anthropic |
| 7 | pptx | `/pptx` | PowerPoint(.pptx) 슬라이드 덱 생성·편집 | Anthropic |
| 8 | xlsx | `/xlsx` | 스프레드시트(.xlsx/.csv) 열기·편집·수식·차트 | Anthropic |
| 9 | skill-creator | `/skill-creator` | 신규 스킬 생성·편집·평가·최적화 | Anthropic |

### 4-3. mattpocock 스킬 — 2종

| # | 스킬 | 호출 | 용도 | 저자 |
|---|------|------|------|------|
| 10 | grill-me | `/grill-me` | 계획·설계 의사결정 트리를 끝까지 압박 인터뷰 | mattpocock |
| 11 | triage-issue | `/triage-issue` | 버그 근본 원인 탐색 → TDD 기반 수정 플랜 → GitHub 이슈 생성 | mattpocock |

### 4-4. 보안/접근성 점검 스킬 — 2종

| # | 스킬 | 호출 | 용도 | 저자 |
|---|------|------|------|------|
| 12 | kwcag-a11y | `/kwcag-a11y` | KWCAG 2.2 웹접근성 3-Tier 검사 (정적 + axe-core + 수동) | 앤 (커스텀) |
| 13 | web-vuln-scan | `/web-vuln-scan` | 행안부/KISA 기반 웹취약점 3-Tier (CWE 49 + OWASP 10 + KISA 28) | 앤 (커스텀) |

### 4-5. 서드파티/유틸 스킬 — 2종

| # | 스킬 | 호출 | 용도 | 저자 |
|---|------|------|------|------|
| 14 | wireframe | `/wireframe` | B&W 와이어프레임 5종 → Clean/Polished 컬러 변형 (병렬 에이전트) | Magdoub |
| 15 | wbs-gantt | `/wbs-gantt` | 단일 HTML 파일 WBS/간트 차트 도구 (브라우저 전용) | 서드파티 |

**커스텀 스킬 총계: 15개**

---

## 5. 룰 파일

> 위치: `~/.claude/rules/`. CLAUDE.md `rules.active` 에서 참조.

| # | 룰 파일 | 로드 조건 | 용도 |
|---|---------|----------|------|
| 1 | `template-protocol.md` | 트리거 키워드(md / 문서 / 회의록 / 작업로그) 감지 시 | 문서 생성 트리거 → 템플릿 강제 적용 |
| 2 | `lessons-learned.md` | 항상 로드 | L1 실수 캐시 (MAX 100, 초과 시 L2 feedback memory로 졸업) |

---

## 6. 템플릿

> 위치: `~/.claude/templates/`. `template-protocol.md` 또는 스킬이 Read 참조.

| # | 템플릿 | 참조 주체 | 용도 |
|---|--------|----------|------|
| 1 | `md-general.md` | template-protocol | 일반 마크다운 4유형 (T1 research / T2 external / T3 roadmap / T4 design) |
| 2 | `meeting-minutes.md` | template-protocol, meeting-minutes-merge | 회의록 표준 구조 |
| 3 | `docwork-log.md` | worklog 스킬 | 문서작업 로그 (`## 프롬프트 #N`) |
| 4 | `debug-log.md` | worklog 스킬 | 디버깅 로그 (`### BUG-NNN`) |
| 5 | `dev-log.md` | worklog 스킬 | 개발 로그 (`### N-M. 서브단계`) |

---

## 7. Hook 시스템

> 위치: `~/.claude/hooks/`.

**현재 상태**: 디렉토리 없음 / 훅 미설치.

과거 사용 훅(백업 참조용):
- `worklog-trigger.sh` (Stop Hook)
- `worklog-timing-start.sh` (UserPromptSubmit Hook)
- `memory-v3-save.sh`, `plan-review-trigger.sh`, `prompt-chain-enforcer.sh`, `debug-residue-check.sh`

→ 경량화 방침으로 모두 제외. 관련 스킬은 **수동 호출**로 작동하도록 재작성됨.

---

## 8. MCP 서버

**현재 상태**: `settings.json`에 MCP 서버 구성 없음.

세션 런타임에 로드되는 MCP (시스템 제공):
- `context7`, `pencil`, `Claude_Preview`, `Claude_in_Chrome`, `mcp-registry`, `ccd_directory`, `ccd_session`, `figma`, `stitch`, `scheduled-tasks`, `plugin_data_hex`, `plugin_engineering_atlassian`, `plugin_product-management_amplitude-eu`, `plugin_product-management_fireflies`

---

## 9. 설정

### 9-1. `~/.claude/CLAUDE.md`

글로벌 지시서. 핵심 섹션:
- **critical** — NO_SYCOPHANCY / VERIFY_BEFORE_REPORT / NO_FALSE_COMPLETION / PARALLEL_FIRST
- **identity** — user: An (Vibe Architect), ai: Ari
- **language** — output: Korean
- **principles** — over_engineering: false, tdd_first: true, atomic_reversible: true
- **behavior** — no_sycophancy, verify_before_report, between_tools_max_words: 25
- **coding** — naming, function_max_lines: 50, type_safety: strict, magic_numbers: false
- **workflow** — plan_doc_first, before/after change hooks, commit_style: Conventional Commits
- **security** — OWASP Top 10 리뷰
- **rules** — `~/.claude/rules/` 자동 로드 설정

### 9-2. `~/.claude/settings.json`

```json
{ "autoUpdatesChannel": "..." }
```

최소 설정 상태. 훅·권한·env 커스터마이징 없음.

### 9-3. 기타 파일

| 파일/폴더 | 역할 |
|-----------|------|
| `CLAUDE_kr.md` | 한글본 (참조용) |
| `history.jsonl` | 명령어 히스토리 |
| `projects/` | 프로젝트별 세션 로그 |
| `sessions/`, `shell-snapshots/`, `session-env/` | 세션 런타임 상태 |
| `cache/`, `downloads/` | 일시 데이터 |
| `backups/` | 내부 백업 |
| `mcp-needs-auth-cache.json` | MCP 인증 캐시 |

---

## 10. 백업

**경로**: `C:\Users\name\.claude_backup_20260424\`

전체 구조(agents/skills/hooks/commands/plugins/rules/templates/workflow/teams 등) 무변경 보존.
본 카탈로그에서 미포함한 컴포넌트는 이 백업에서 선별 재이전 가능.

---

## 11. 기능별 빠른 참조

| 하고 싶은 것 | 호출/도구 |
|-------------|----------|
| 회의록 작성 (단일 소스) | "회의록 만들어줘" → `template-protocol.md` → `meeting-minutes.md` 템플릿 |
| 회의록 병합 (메모+대본) | "회의록 합쳐줘" → `meeting-minutes-merge` 스킬 |
| 작업 로그 기록 | "작업로그 기록해줘" → `worklog` 스킬 → 4-Layer 분석 → docwork/debug/dev 중 선택 |
| JSP/eGov 레거시 수정 | "이거 안 돼", "이 화면 깨져" → `tdd-fix` 스킬 |
| 문서 번역 | `translation-specialist` 스킬 |
| Word/PDF/PPT/Excel 조작 | `docx`/`pdf`/`pptx`/`xlsx` 스킬 |
| 웹접근성 검사 | `kwcag-a11y` |
| 웹취약점 점검 | `web-vuln-scan` |
| 와이어프레임 생성 | `wireframe` |
| WBS/간트 관리 | `wbs-gantt` |
| 플랜 압박 인터뷰 | `grill-me` |
| 버그 triage | `triage-issue` |
| 스킬 만들기/평가 | `skill-creator` |
| 복잡 시스템 분해 | `complexity-resolver` 에이전트 |
| 다각도 분석 | `multidimensional-analyst` 에이전트 |
| 의사결정 | `balanced-judge` 또는 `integrated-sage` 에이전트 |
| 코드 리뷰 (엣지/논리/보안) | `edge-case-reviewer` / `logic-reviewer` / `security-reviewer` 에이전트 |
| 플랜 독립 검증 | `plan-verifier` 에이전트 |
| 통합 지혜·최종 판단 | `integrated-sage` 에이전트 |

---

## 집계 요약

| 범주 | 개수 | 비고 |
|------|------|------|
| 빌트인 서브에이전트 | 5 | Anthropic 제공 |
| 커스텀 서브에이전트 | 14 | 인지 10 + 리뷰 3 + 플랜 1 |
| 빌트인/플러그인 스킬 | 다수 | 세션 런타임 로드 |
| 커스텀 스킬 | 15 | 자작 4 + Anthropic 5 + mattpocock 2 + 보안/접근성 2 + 서드파티 2 |
| 룰 파일 | 2 | template-protocol, lessons-learned |
| 템플릿 | 5 | md-general, meeting-minutes, 3종 log |
| 훅 | 0 | 경량 방침으로 제외 |
| MCP 서버 (local config) | 0 | 세션 런타임은 별도 |

---

*Claude Code Component Catalog — `~/.claude/Claude_Code_Component_Catalog.md`*
