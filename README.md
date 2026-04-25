# Claude Code Simple Setting

이 패키지는 **Claude Code** 환경 설정을 다른 PC(Windows / macOS / Linux / WSL)로 그대로 옮겨 쓸 수 있게 만든 휴대용 설정 번들이다.

원본 위치: `C:\Users\name\.claude\` (Windows) — 경량 리셋 후 안정 상태 기준 스냅샷.

---

## 패키지 구성

```
Claude_Simple_Setting/
├─ README.md                       ← 이 파일
├─ install/
│  ├─ install.sh                   ← macOS / Linux / WSL / Git Bash 설치 스크립트
│  └─ install.ps1                  ← Windows PowerShell 설치 스크립트
└─ .claude/                        ← 그대로 ~/.claude/ 에 들어가는 페이로드
   ├─ CLAUDE.md                    ← 글로벌 지시문 (영문 정본)
   ├─ CLAUDE_kr.md                 ← 글로벌 지시문 (한글본 / 참조용)
   ├─ Claude_Code_Component_Catalog.md  ← 전체 구성 카탈로그
   ├─ settings.json                ← 자동 업데이트 채널, 상태라인 설정
   ├─ settings.local.json          ← 로컬 권한 허용 목록 (Windows scoop 포함 — 필요 시 수정)
   ├─ statusline.sh                ← cc-statusline v1.4.0 커스텀 상태라인
   ├─ agents/                      ← 커스텀 서브에이전트 14개 (.md)
   ├─ skills/                      ← 커스텀 스킬 15개 (디렉토리)
   ├─ rules/                       ← lessons-learned, template-protocol
   └─ templates/                   ← 5종 마크다운 템플릿
```

총 **281 파일**(에이전트 14 + 스킬 15 + 룰 2 + 템플릿 5 + 설정 6).

---

## 무엇이 포함되었나

### 1. 커스텀 서브에이전트 14개 — `agents/`

| 분류 | 에이전트 |
|------|----------|
| Cognitive (10) | `insight-explorer`, `multidimensional-analyst`, `connection-creator`, `problem-reframer`, `solution-innovator`, `insight-amplifier`, `learning-evolver`, `complexity-resolver`, `balanced-judge`, `integrated-sage` |
| Review (3) | `edge-case-reviewer`, `logic-reviewer`, `security-reviewer` |
| Plan (1) | `plan-verifier` |

### 2. 커스텀 스킬 15개 — `skills/`

| 분류 | 스킬 |
|------|------|
| 자작 (4) | `worklog`, `meeting-minutes-merge`, `tdd-fix`, `translation-specialist` |
| Anthropic 공식 (5) | `docx`, `pdf`, `pptx`, `xlsx`, `skill-creator` |
| mattpocock (2) | `grill-me`, `triage-issue` |
| 보안/접근성 (2) | `kwcag-a11y`, `web-vuln-scan` |
| 서드파티 (2) | `wireframe`, `wbs-gantt` |

### 3. 룰 / 템플릿

- 룰: `template-protocol.md` (트리거 키워드 → 템플릿 강제), `lessons-learned.md` (L1 실수 캐시)
- 템플릿: `md-general.md`, `meeting-minutes.md`, `docwork-log.md`, `debug-log.md`, `dev-log.md`

### 4. 글로벌 지시문(`CLAUDE.md`) 핵심

- **CRITICAL**: 비위맞추기 금지 / 검증 후 보고 / 완료 위장 금지 / 병렬 우선
- **identity**: user=An (Vibe Architect), ai=Ari
- **language**: 출력 한국어, 코드/파일명은 원본 유지
- **coding**: 함수 50줄 이하, 타입 안전성 strict, OWASP Top10 리뷰
- **rules.active**: `template-protocol.md`, `lessons-learned.md` 자동 로드

전체 카탈로그는 `.claude/Claude_Code_Component_Catalog.md` 참조.

### 5. 무엇이 **빠져 있나** (의도적 제외)

| 제외 대상 | 이유 |
|-----------|------|
| `.credentials.json` | 인증 토큰 — 절대 공유 금지 |
| `history.jsonl` | 개인 명령어 기록 |
| `projects/`, `sessions/`, `shell-snapshots/`, `session-env/` | 세션 런타임 상태 |
| `cache/`, `downloads/`, `paste-cache/` | 임시 데이터 |
| `backups/` | 내부 백업 (수십 GB 가능) |
| `statusline.log`, `mcp-needs-auth-cache.json` | 로그/캐시 |

---

## 설치 — 빠른 시작

> 새 PC에서 Claude Code를 먼저 설치해 두자: <https://docs.claude.com/en/docs/claude-code>

### Windows (PowerShell)

```powershell
# 1) 이 폴더를 새 PC로 복사 (USB / OneDrive / git clone 등)
# 2) PowerShell을 열고 패키지 루트로 이동
cd C:\path\to\Claude_Simple_Setting

# 3) 설치 (대화형)
.\install\install.ps1

# 옵션
.\install\install.ps1 -Force      # 기존 ~/.claude 백업 후 덮어쓰기
.\install\install.ps1 -Merge      # 기존 파일은 보존, 빠진 파일만 추가
.\install\install.ps1 -DryRun     # 실제 변경 없이 미리보기
```

PowerShell 실행 정책 오류가 나면 한 번만 다음을 실행:
```powershell
Set-ExecutionPolicy -Scope CurrentUser -ExecutionPolicy RemoteSigned
```

### macOS / Linux / WSL / Git Bash

```bash
# 1) 패키지 루트로 이동
cd /path/to/Claude_Simple_Setting

# 2) 설치 (대화형)
bash install/install.sh

# 옵션
bash install/install.sh --force     # 백업 후 덮어쓰기
bash install/install.sh --merge     # 기존 보존, 빠진 것만 추가
bash install/install.sh --dry-run   # 미리보기
```

설치 스크립트가 하는 일:
1. 기존 `~/.claude/`가 있으면 `~/.claude.backup_YYYYMMDD_HHMMSS/`로 백업 (force 모드)
2. `.claude/` 페이로드를 `~/.claude/`로 복사
3. `statusline.sh`에 실행 권한 부여 (Unix 계열)

---

## 설치 후 검증

```bash
claude /doctor          # Claude Code 설정 점검
claude /agents          # 커스텀 에이전트 14개 + 빌트인 5개가 보여야 함
claude /skills          # 커스텀 스킬 15개가 보여야 함 (또는 /help 에서 슬래시 명령으로)
```

빠르게 확인할 일:
- 글로벌 지시문이 적용되어 한국어로 응답하는가?
- `/worklog`, `/meeting-minutes-merge`, `/tdd-fix` 같은 자작 슬래시가 잡히는가?
- 상태라인에 디렉토리 / git / 모델 / 컨텍스트가 표시되는가?

---

## 플랫폼별 주의사항

### 1) `statusline.sh` 의존성 (전 플랫폼 공통)

- `bash` 필수 — Windows에서는 **Git for Windows**의 `bash`가 PATH에 있어야 한다.
  - 설치: <https://git-scm.com/download/win> (기본 옵션으로 설치하면 PATH에 자동 등록)
- `jq` 권장 — JSON 파싱 정확도가 올라간다. 없어도 bash 폴백으로 동작은 한다.
  - macOS: `brew install jq`
  - Linux: `sudo apt install jq` (Debian/Ubuntu) / `sudo dnf install jq` (Fedora)
  - Windows: `scoop install jq` 또는 `winget install jqlang.jq`

### 2) `settings.local.json` — 권한 허용 목록

이 파일에는 다음 권한이 미리 들어 있다:
```json
{
  "permissions": {
    "allow": ["Bash(jq --version)", "Bash(scoop install *)"]
  }
}
```

- `Bash(scoop install *)`은 **Windows 전용**이다.
- macOS/Linux 사용자는 필요 시 다음과 같이 바꿔도 좋다:
  ```json
  { "permissions": { "allow": ["Bash(jq --version)", "Bash(brew install *)"] } }
  ```
- 그대로 둬도 동작에 문제는 없다(매칭이 안 될 뿐).

### 3) 경로 표기 — `CLAUDE.md`가 가리키는 위치

`CLAUDE.md`는 룰 디렉토리를 `~/.claude/rules/`로 참조한다. 이는 모든 플랫폼에서 동일하게 동작한다(Windows에서도 Claude Code 내부에서는 `~`을 홈으로 해석한다).

### 4) `Claude_Code_Component_Catalog.md`의 절대 경로

문서 안의 일부 경로는 원본 PC 기준(`C:\Users\name\.claude\`)이다. 새 PC에서 무시해도 되며, 거슬리면 자기 환경 경로로 일괄 치환하자.

### 5) `settings.json`의 statusline 명령

```json
{ "statusLine": { "type": "command", "command": "bash .claude/statusline.sh", "padding": 0 } }
```

`bash`가 PATH에 없거나 상태라인을 끄고 싶으면 이 블록을 통째로 지우거나 다음으로 바꾼다:
```json
{ "statusLine": { "type": "default" } }
```

---

## 업데이트 / 동기화 워크플로우

### A. 한쪽 PC에서 변경 후 다른 PC로 반영

1. 원본 PC에서 변경(예: 새 스킬 추가, `CLAUDE.md` 수정)
2. 변경된 파일들을 이 패키지의 `.claude/` 안 동일 경로로 복사
3. 새 PC에서 `install.sh --merge` 또는 `install.ps1 -Merge` 실행
   - merge 모드는 기존 파일을 **건드리지 않고** 빠진 파일만 추가
   - 덮어쓰고 싶으면 `--force` / `-Force` 사용

### B. 깃 저장소로 관리(권장)

```bash
cd Claude_Simple_Setting
git init && git add . && git commit -m "initial bundle"
git remote add origin <your-private-repo>
git push -u origin main
```

PC 간 동기화는 `git pull` → `install.* --merge`만 반복.

> ⚠️ 절대 `.credentials.json`이나 다른 토큰 파일을 커밋하지 말 것. 이 패키지는 처음부터 그런 파일을 포함하지 않는다.

---

## 제거 / 롤백

설치 스크립트는 `force` 모드일 때 기존 `~/.claude/`를 `~/.claude.backup_<타임스탬프>/`로 자동 백업한다. 되돌리려면:

```bash
# macOS / Linux
rm -rf ~/.claude
mv ~/.claude.backup_20260425_140000 ~/.claude
```

```powershell
# Windows
Remove-Item -Recurse -Force $HOME\.claude
Move-Item $HOME\.claude.backup_20260425_140000 $HOME\.claude
```

---

## 라이선스 / 출처

- Anthropic 공식 스킬(`docx`, `pdf`, `pptx`, `xlsx`, `skill-creator`)은 Anthropic의 라이선스를 따른다.
- `grill-me`, `triage-issue`는 mattpocock의 공개 스킬을 기반으로 한다.
- `wireframe`(Magdoub), `wbs-gantt`(서드파티)는 각 저작자 라이선스를 따른다.
- 그 외 자작 스킬·에이전트·룰·템플릿은 사용자(앤) 본인 자산.

---

## 트러블슈팅

| 증상 | 해결 |
|------|------|
| `/agents`에 커스텀 에이전트가 안 보임 | `~/.claude/agents/` 안에 `.md`가 들어갔는지 확인. Claude Code 재시작. |
| 슬래시 스킬 자동완성이 안 됨 | `~/.claude/skills/<skill>/SKILL.md` 또는 디렉토리 구조가 깨졌는지 확인. |
| 상태라인이 비어 있음 | Windows: Git Bash 설치 / PATH 확인. 모든 플랫폼: `jq` 설치 권장. |
| PowerShell이 install.ps1 실행 거부 | `Set-ExecutionPolicy -Scope CurrentUser RemoteSigned` 한 번 실행. |
| 한국어로 응답하지 않음 | `~/.claude/CLAUDE.md`가 정상 복사됐는지, 다른 프로젝트의 `CLAUDE.md`가 우선 적용 중인지 확인 (프로젝트 > 글로벌). |

문제가 계속되면 `claude /doctor` 출력과 함께 물어볼 것.
