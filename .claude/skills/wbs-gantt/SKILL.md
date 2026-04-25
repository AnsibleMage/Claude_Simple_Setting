---
name: wbs-gantt
description: Lightweight single-file WBS/Gantt chart tool for project management. Use this skill whenever the user asks about project schedules, WBS, Gantt charts, task tracking, milestone management, or wants to manage a project timeline visually — even if they don't use these exact words. Runs entirely in the browser with no server or install required. Customizable and shareable as a single HTML file.
---

# WBS Gantt (standalone)

프로젝트 WBS와 간트차트를 한 파일로 관리하는 브라우저 툴. 서버·빌드·설치 과정 없이 `wbs-gantt.html`을 열기만 하면 동작합니다. 데이터는 로컬에 저장되며 JSON으로 내보내기/가져오기 가능.

## Claude 동작 안내

이 스킬이 트리거될 때:

1. **파일 제공**: `~/.claude/skills/wbs-gantt/wbs-gantt.html`을 사용자가 원하는 위치에 복사하거나 경로를 안내한다
2. **사용법 설명**: 아래 "써 보기" 섹션 기반으로 안내한다
3. **초기 데이터 커스터마이즈 요청 시**: `sample-data.json`을 참조해 JSON 구조에 맞춰 데이터를 제공한다. 빌드가 필요한 경우 `_build.js`는 외부 소스 레포 구조(index.html + css/ + js/)를 필요로 하므로, 현재 번들된 HTML에 직접 시드 스크립트를 수정하는 방향을 권장한다
4. **기능 질문**: 아래 "주요 기능" 섹션을 바탕으로 답변한다

## 써 보기

1. `wbs-gantt.html`을 다운로드
2. 더블클릭 → 기본 브라우저에서 열림
3. 첫 실행 시 **샘플 프로젝트("웹사이트 리뉴얼")** 가 자동으로 표시됩니다 — 기능 둘러보기용
4. 편집을 한 번이라도 하면 그 시점부터 본인 데이터가 `localStorage`에 유지되고, 샘플은 더 이상 덮어쓰지 않습니다
5. 완전히 깨끗하게 시작하고 싶으면 브라우저 devtools → Application → Local Storage에서 `gantt-*` 키 삭제

## 주요 기능

- **섹션별 그룹핑** + 과업 드래그 정렬
- **간트바** 시각화 (진행률·지연 자동 표시)
- **하위 과업**: 체크리스트 형태, 완료 비율에 따라 상위 과업 상태 자동 산출
- **담당자/차수(1차/2차)/긴급 플래그** 필터
- **변경 이력**: 시작일/종료일 변경 시 사유 기록
- **보고서**: 프로젝트 리포트 + Excel/HTML/PDF 내보내기
- **가져오기/내보내기**: JSON 파일로 데이터 백업·공유

## 데이터 저장

- 기본은 브라우저 `localStorage`에 자동 저장
- 백업·팀 공유가 필요하면 상단 메뉴에서 JSON 내보내기

## 커스터마이즈

단일 파일이라 에디터로 열어 `<style>`·`<script>` 블록을 직접 수정하면 됩니다. 구조가 필요하면 원본 저장소의 `index.html` + `css/` + `js/` 구성을 참조.

## 라이선스/출처

사내 공유용 자작 툴. 자유롭게 수정·배포하세요.
