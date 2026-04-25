# Worklog Skill — Examples

Five real-world case studies demonstrating the 4-Layer decision process and the resulting log entries. When a judgment call is ambiguous, consult the most similar case in this document.

> **Note**: The concrete project names (`4301_정원도시서울`, `서울연구원 문서자동화`, etc.) and absolute paths (`C:\...\Obsidian Vault\...`, `C:\dev\axdev\...`) shown in the cases below are **examples taken from the original author's actual projects**. New users should substitute their own project names and paths. The analysis process and decision logic apply identically regardless of environment.

---

## Case 1: docwork only — Screen Design Reverse Engineering

### Situation

The user requested: "화면설계 여기를 분석해서 사용한 스킬 워크트리 등을 찾아서 신규 엠디 문서를 만들어줘 01_ 시작해줘". Project: 4301_정원도시서울.

### 4-Layer Signal Analysis

**Layer 1: File Signals**
- Created file: `01_화면설계_스킬_워크트리_분석.md` (`.md`)
- Modified files: none
- **Verdict**: new `.md` creation → **docwork** (high)

**Layer 2: Tool Signals**
- Tool calls: Bash(find×2) + Read(×7 — document structure / validation report / common rules / standards survey / description / generate-pptx.js / settings.local.json) + Write(×2)
- Chain: none (standalone analysis task)
- Agents: none
- Skills: none
- **Verdict**: Read + Write centric + analysis work → **docwork** (high)

**Layer 3: Prompt Intent**
- Keywords: "분석해서", "찾아서", "신규 엠디 문서를 만들어줘"
- **Verdict**: "analyze" + "make a doc" → **docwork** (high)

**Layer 4: Output Outcome**
- 1 new md document (v1.0.0, 7 sections + Release Notes)
- **Verdict**: **docwork** (high)

**Integrated confidence**: docwork **high** (all layers agree)

### Storage Path Decision

- User-specified path: "화면설계 폴더에 만들어줘" → no existing log file in that folder
- Project root detected: `Obsidian Vault/4000_inodis_projects/4300_프로젝트/4301_정원도시서울/기능개선과업/도시공원통합관리/화면설계/`
- Existing filename patterns: mix of `화면설계_*.md` and `01_*.md`
- **Decision**: This turn produced an analysis md, so **no separate worklog is created**. Record into Claude global memory (`2604_142_screen_design_workflow_analysis.md`) instead. If a project-level worklog is needed, the user must request it explicitly.

### docwork-log entry example (hypothetical)

If this project had had a `docwork-log.md`, the entry would have looked like:

```markdown
## 프롬프트 #7

- **입력**: "C:\Users\name\Documents\Obsidian Vault\4000_inodis_projects\4300_프로젝트\4301_정원도시서울\기능개선과업\도시공원통합관리\화면설계 여기를 분석해서 사용한 스킬 워크트리 등을 찾아서 신규 엠디 문서를 만들어줘 01_ 시작해줘"

- **수행 내용**:
  - 분석/판단: Simple Task — 화면설계 폴더 전체 리버스 엔지니어링. 체인 선택 없이 탐색 + Write로 완결 가능
  - 오케스트레이션: 없음 (단독 작업)
  - 도구 호출 흐름: Bash(find×2) → Read(×7 핵심 문서 병렬) → Write(분석 문서 + 메모리)
  - 설계 판단: 명시적 증거(frontmatter, 도구 로그, .claude/settings.local.json) + 패턴 기반 추정(5옵션 CSS, 검증보고서 심각도 분류) 2단 구조로 분석. 결과를 "명시 6종 / 추정 5종 / 8단계 진화 / 5반복 패턴 / 5위험" 으로 정량화

- **수행 결과**: 화면설계 폴더에 `01_화면설계_스킬_워크트리_분석.md` v1.0.0 생성 — 7개 섹션 구성, 향후 3차 관리자페이지 재편 작업의 워크트리 전략 포함.

- **생성/수정 파일**:

| 파일 | 동작 | 변경 내용 |
|------|------|----------|
| `화면설계/01_화면설계_스킬_워크트리_분석.md` | 신규 생성 | v1.0.0, 7개 섹션 + Release Notes. 명시 스킬 6종 + 추정 5종 + 진화 타임라인 8단계 + 권장 워크트리 + 강점 5·위험 5 |

- **실행 통계**: Bash ×2, Read ×7, Write ×2 | Chain: 없음 | Agent: 없음 | Skill: 없음
```

---

## Case 2: dev only — TDD Phase Completion

### Situation

Hypothetical project. The user said: "Phase 1 PDF 가공 모듈 TDD로 구현해줘. 17개 테스트 먼저 쓰고 구현해". 서울연구원 문서자동화 type.

### 4-Layer Signal Analysis

**Layer 1: File Signals**
- New: `tests/test_pdf_processor.py`, `src/pdf_processor.py`
- New `.py` test file + source file
- **Verdict**: **dev** (high)

**Layer 2: Tool Signals**
- Chain: DevChain (requirements_analyst → system_architect → code_developer → (reviewer parallel))
- Bash: `pytest tests/test_pdf_processor.py` multiple times
- **Verdict**: **dev** (high) — classic DevChain

**Layer 3: Prompt Intent**
- Keywords: "Phase 1", "TDD", "17개 테스트 먼저", "구현"
- **Verdict**: **dev** (high)

**Layer 4: Output Outcome**
- Phase 1 ✅ completion gate passed (17/17 passed)
- 1 bug fix along the way (np.bool_ type) → debug-log needs a partial entry too
- **Verdict**: **dev** primary + **debug** secondary (mixed case)

**Integrated confidence**: dev **high**, debug **medium** (1 bug)

### Storage Path Decision

- Project root: `C:\dev\axdev\01_서울연구원_문서자동화\03_개발\`
- Existing files: `doc/05_개발로그.md`, `doc/06_디버깅로그.md` exist
- **Decision**:
  - dev-log → append to `doc/05_개발로그.md`
  - debug-log → append to `doc/06_디버깅로그.md` (BUG-001 np.bool_)

### dev-log entry

```markdown
## Phase 1: PDF 가공

### 1-1. 테스트시트 (🔴 Red)
- `tests/test_pdf_processor.py` → ✅ 작성 (17개 테스트)
- 테스트 항목: blank page 감지, back cover RGB diff, thumbnail 생성, 암호화 등
- 최초 실행: **17 failed** (모듈 미존재 — 정상)

### 1-2. 구현 (🟢 Green)
- `src/pdf_processor.py` → ✅ 작성
  - `detect_blank_pages()` — 72 DPI 렌더링, white ≥ 99.5%
  - `detect_back_cover()` — 앞표지 vs 마지막 RGB 차이 ≤ 30
  - `generate_thumbnail()` — 150 DPI → 300px PNG, 가로형 crop
  - `process_pdf()` — 전체 파이프라인
- 최초 실행: **15 passed, 2 failed**

### 1-3. 버그 수정 (🔄)

| # | 버그 | 원인 | 수정 | 디버깅로그 |
|---|------|------|------|----------|
| 1 | np.bool_ 타입 불일치 | np.abs().sum() <= 30 이 np.bool_ 반환 | return bool(...) 캐스팅 | [[디버깅로그#BUG-001]] |

수정 후 재실행: **17 passed, 0 failed** ✅

### 1-4. 샘플 3건 테스트
- OR (2025-OR-61): ✅ 통과 (41→40p, 뒤표지 삭제, 썸네일 300px)
- PR (2024-PR-68): ✅ 통과
- BR (2025-BR-18): ✅ 통과

**Phase 1 ✅ 완료**
```

### debug-log entry (cross-reference)

```markdown
### BUG-001: np.bool_ 타입 불일치 (Phase 1)

- **증상**: `test_detect_back_cover` 실패 — `assert isinstance(result, bool)` 실패
- **원인**: `np.abs(first_avg - last_avg).sum() <= 30` 반환값이 `np.bool_` 타입
- **파일**: `src/pdf_processor.py` L76
- **영향 범위**: `detect_back_cover()` 반환값을 bool로 비교하는 모든 호출자
- **수정**:
  ```python
  # Before
  return rgb_diff <= BACK_COVER_RGB_THRESHOLD
  # After
  return bool(rgb_diff <= BACK_COVER_RGB_THRESHOLD)
  ```
- **검증**: 17/17 통과
- **교훈**: NumPy 비교 연산은 `np.bool_` 반환. Python 원시 타입이 필요하면 명시적 `bool()` 캐스팅 필수.
```

### Mixed case handling

- **Primary log**: `dev-log` (Phase 1 completion is the core achievement)
- **Secondary log**: `debug-log` (all 6 fields for BUG-001)
- **Cross-reference**: mini table in dev-log 1-3 → `[[디버깅로그#BUG-001]]`
- Both files appended; frontmatter `updated` refreshed in both

---

## Case 3: debug only — 3-Reviewer Critical Remediation

### Situation

Phase 1 TDD implementation is done; three reviewers (security/logic/edge-case) each raised Critical issues. Only code fixes and re-verification were performed. No new features.

### 4-Layer Signal Analysis

**Layer 1: File Signals**
- Modified: `src/pdf_processor.py`, `src/config.py`
- New: none
- Fixes reflecting reviewer feedback
- **Verdict**: **debug** (high)

**Layer 2: Tool Signals**
- Agents: security-reviewer, logic-reviewer, edge-case-reviewer (parallel)
- Bash: `pytest` re-run (after Critical fixes)
- **Verdict**: **debug** (high) — reviewer + verification loop

**Layer 3: Prompt Intent**
- Keywords: "security-reviewer Critical 반영", "수정해"
- **Verdict**: **debug** (high)

**Layer 4: Output Outcome**
- 0 new features, 4 bug fixes, 17/17 re-passed
- **Verdict**: **debug** (high)

**Integrated confidence**: debug **high**

### Storage Path Decision

- Append to `doc/06_디버깅로그.md`

### debug-log entry

```markdown
### BUG-002: PDF_PASSWORD 하드코딩 (세션 1, security-reviewer)

- **증상**: security-reviewer Critical — `PDF_PASSWORD = "sdibook"` 소스 코드에 노출
- **원인**: 초기 구현 시 편의상 하드코딩
- **파일**: `src/config.py` L30
- **영향 범위**: 소스 코드 유출 시 PDF 잠금 비밀번호 노출
- **수정**: `os.getenv("PDF_PASSWORD", "sdibook")` — .env에서 로드, 기본값 유지
- **검증**: 17/17 통과, .env에 `PDF_PASSWORD=sdibook` 추가
- **교훈**: 비밀번호는 항상 환경변수. 기본값 유지는 개발 편의성과 보안 간 트레이드오프.

### BUG-003: CMS_PASS 기본값에 실제 비밀번호 (세션 1, security-reviewer)
... (동일 포맷)

### BUG-004: fitz.open() 무방비 (세션 1, security-reviewer)
...

### BUG-005: doc.close() finally 미보장 (세션 1, security-reviewer)
...
```

### Additional consideration

- Should dev-log get a one-liner too? → **Not needed**. This isn't a new Phase entry but the wrap-up of the QA stage of an existing Phase. dev-log already recorded `Phase 1 ✅ 완료`, so a duplicate is redundant.
- However, add a summary to the `1-5. 3-Reviewer 교차검증` section of dev-log.

---

## Case 4: dev + debug mixed — Bugs Discovered During Feature Development

### Situation

During Phase 2 data extraction module development. New feature code plus 5 LLM-response type-mismatch bugs discovered and fixed along the way.

### 4-Layer Signal Analysis

**Layer 1: File Signals**
- New: `tests/test_data_extractor.py` (26 tests), `src/data_extractor.py`
- Modification context: edge-case defense logic added during implementation
- **Verdict**: **dev** primary + **debug** secondary (high)

**Layer 2: Tool Signals**
- DevChain: requirements_analyst → code_developer → (logic ∥ edge-case reviewer)
- Sequential agent composition + verification loop
- **Verdict**: **dev** primary (DevChain is a dev signal)

**Layer 3: Prompt Intent**
- Keywords: "Phase 2 구현", "edge case 방어도"
- **Verdict**: **dev** (high)

**Layer 4: Output Outcome**
- Phase 2 complete (26/26)
- BUG-007 ~ BUG-012, 6 bugs fixed in total
- **Verdict**: **dev** primary + **debug** secondary

### Storage Path Decision

- Append to `doc/05_개발로그.md` (Phase 2 sub-steps added)
- Append to `doc/06_디버깅로그.md` (BUG-007 ~ BUG-012)

### dev-log entry

```markdown
## Phase 2: 데이터 추출

### 2-1. 테스트시트 (🔴 Red)
- `tests/test_data_extractor.py` → ✅ 작성 (26개 테스트)
- Mock: MOCK_CLAUDE_RESPONSE 기반
- 최초 실행: **22 failed, 4 passed** (utils 테스트만 통과 — 정상)

### 2-2. 구현 (🟢 Green)
- `src/data_extractor.py` → ✅ 작성
  - `parse_claude_response()` — Claude 응답 정규화
  - `generate_content_html()` — HTML 서식
  - `build_output()` — 18필드 통합 dict
  - `call_claude_api()` — Claude API 호출
  - `extract()` — Phase 2 메인
- 최초 실행: **20 passed, 6 failed**

### 2-3. 버그 수정 (🔄)

| # | 버그 | 원인 | 수정 | 디버깅로그 |
|---|------|------|------|----------|
| 7 | response.content 빈 리스트 IndexError | rate limit/filter로 빈 응답 가능 | 빈 리스트 체크 추가 | [[디버깅로그#BUG-007]] |
| 8 | json.loads() 실패 미처리 | LLM 비정상 JSON | try/except + regex 정제 | [[디버깅로그#BUG-008]] |
| 9 | 대용량 PDF 메모리 폭발 | 32MB API 제한 미검증 | 사전 file_size 검증 | [[디버깅로그#BUG-009]] |
| 10 | keywords str 타입 → 글자 분리 | list 가정 코드 | isinstance 체크 + split | [[디버깅로그#BUG-010]] |
| 11 | author list 타입 → AttributeError | str 가정 | isinstance + join | [[디버깅로그#BUG-011]] |
| 12 | HTML 특수문자 미이스케이프 | raw HTML 삽입 | html.escape() 적용 | [[디버깅로그#BUG-012]] |

수정 후 재실행: **26 passed, 0 failed** ✅

### 2-4. 전체 테스트
- Phase 1 + Phase 2 통합: **43/43 passed** ✅

**Phase 2 ✅ 완료**
```

### debug-log entry

(Record BUG-007 ~ BUG-012 each with all 6 required fields. Same format as Case 3.)

### Mixed case handling principles

- **Primary log = dev-log** (Phase progress is the core; bugs are byproducts of the process)
- **Secondary log = debug-log** (all 6 fields for each of the 6 bugs)
- **One-way cross-reference**: dev → debug (links only in dev-log; debug-log is self-contained)
- Refresh frontmatter `updated` in both files

---

## Case 5: Simple Q&A — The Classic "Don't Skip" Case

### Situation

The user asked: "현재 설정된 폴더가 어디?". Claude replied: "현재 작업 디렉토리는 `C:\Users\name\Documents\Obsidian Vault` 입니다". No tool calls, no file changes.

### 4-Layer Signal Analysis

**Layer 1: File Signals**
- No file changes
- **Verdict**: neutral

**Layer 2: Tool Signals**
- No tool calls
- **Verdict**: neutral

**Layer 3: Prompt Intent**
- Keyword: "어디?" — information-lookup intent
- **Verdict**: if forced to classify, **docwork** (exploration/confirmation intent)

**Layer 4: Output Outcome**
- Text response only
- **Verdict**: neutral

**Integrated confidence**: **low** — the case where the temptation to skip logging is strongest

### Logging Principle

**Log it anyway.** This is the core lesson of the worklog-skip-prevention principle.

### docwork-log entry (minimal format)

```markdown
## 프롬프트 #16

- **입력**: "현재 설정된 폴더가 어디?"
- **수행 내용**: 시스템 환경 정보의 "Primary working directory" 값을 확인하여 답변. 도구 호출 없음.
- **수행 결과**: 현재 작업 폴더를 `C:\Users\name\Documents\Obsidian Vault` 로 안내.
- **실행 통계**: 도구 호출 없음
```

Five lines, but better than a skip. Reasons:
1. Preserves number continuity (#15 → #16 → #17 flows naturally)
2. Eliminates "why did we stop here?" doubt in future sessions
3. Even simple Q&A is part of the session context

### Lesson from this case

The most frequent point where Claude skips the worklog is exactly this "seemingly meaningless small Q&A". Example of a real skip:

> "도커 기동→curl 확인→스크린샷 분석→운영기 비교→구현 방향 논의까지 프롬프트 9개를 워크로그에 기록하지 않음"

A large portion of those 9 prompts were probably "simple checks / questions / discussions". Claude decided "this probably doesn't need to be logged", and 9 entries were lost. The whole reason this skill exists is to **block** that judgment.

**Rule: Log even when confidence is low. Leave at least one line.**

---

## Edge Cases Summary

| Situation | Handling |
|-----------|----------|
| Reply is a single sentence | Minimum 5-line entry in docwork-log |
| User replies only "응", "ok" | Confirmation of the previous prompt. Minimal entry. |
| First turn right after `/compact` | Read the file to check the last number, then increment (exception Read permitted) |
| HotfixChain emergency fix | Fix first, log after. But always log. |
| Teammate session | Do not log. Lead integrates later. |
| Project cannot be determined | Fall back to `~/.claude/.memory/` memory |
| Edit failure during log recording | Retry. If repeated failures, report to user. |

---

**Last updated**: 2026-04-14
