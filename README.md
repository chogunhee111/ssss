# 던전 영지 장부 MVP

Godot 4 기반 2D UI 중심 던전 영지 경영 오토배틀 로그라이트 뼈대입니다.

## 현재 목표

- 더미 데이터 기반 화면 전환
- 공통 카드와 공통 정보창 재사용
- 36개월 월간 턴 루프
- 더미 원정, 생산, 급여, 빚 상환, 불만, 범람, 습격 처리
- 월말 정산과 최종 성적표 표시

## 구조 원칙

- `scripts/managers`: 계산과 상태 변경 담당
- `scripts/screens`: 화면 표시와 입력 요청 담당
- `scripts/common`: 재사용 UI 컴포넌트 담당
- `scripts/core/UIAssetDB.gd`: `assets/generated_ui` 이미지 참조와 다크 판타지 UI 색상/스타일 담당
- UI는 결과 계산을 직접 하지 않고 Manager 메서드만 호출합니다.
- 캐릭터 정보창과 건물 상세 정보는 화면별로 새로 만들지 않고 공통 씬을 씁니다.
- 이미지에 포함된 텍스트는 사용하지 않습니다. 모든 실제 텍스트와 숫자는 Godot Label/Button에서 표시합니다.
- `reference_screens` 이미지는 레이아웃 참고용이며 실제 화면 배경으로 사용하지 않습니다.
- 현재 화면은 placeholder 중심입니다. 이미지 시트는 `UIAssetDB`에만 남겨 두고, 카드/패널은 나중에 개별 PNG를 연결할 수 있는 필드만 열어 둡니다.
- 카드 이미지는 개별 PNG만 사용합니다. `assets/generated_ui/buildings/<building_id>.png`, `assets/generated_ui/portraits/<mercenary_id>.png`가 있으면 자동 연결되고, 없으면 placeholder가 유지됩니다.
- 주요 화면은 좌측 요약, 중앙 목록/작업, 우측 상세/의뢰 3컬럼 구조를 기본으로 합니다.

## 주요 씬

- `scenes/main/Main.tscn`: TopBar, ScreenContainer, PopupLayer 구성
- `scenes/screens/EstateScreen.tscn`: 건물 카드와 턴 종료
- `scenes/screens/DungeonScreen.tscn`: 1개 원정대 편성
- `scenes/screens/LodgeScreen.tscn`: 보유 용병 관리
- `scenes/screens/GuildScreen.tscn`: 더미 용병 고용
- `scenes/screens/MonthlyReportScreen.tscn`: 월말 정산
- `scenes/screens/EndingReportScreen.tscn`: 최종 성적표와 엔딩
- `scenes/common/ResourceBar.tscn`: 상단 자원 바 공통 UI
- `scenes/common/ResourceChip.tscn`: TopBar 자원/상태 칩
- `scenes/common/StatBar.tscn`: 불만/범람 등 수치 바
- `scenes/common/CharacterInfoPanel.tscn`: 숙소 우측 용병 상세 패널

## 확장 위치

- 새 자원 추가: `GameState.gd`, `EconomyManager.gd`, 관련 공통 표시 컴포넌트
- 새 건물 추가: `GameState._make_buildings()`, 필요 시 화면은 자동 카드 표시
- 새 원정 목적 추가: `ExpeditionManager.GOALS`, `GOAL_ORDER`
- 엔딩 분기 추가: `EndingManager._pick_ending_title()`
- 실제 전투 확장: `BattleManager.resolve_expedition()`
- 새 UI 이미지 연결: `UIAssetDB.gd`의 `_sheets`, `_icon_regions`, `_building_regions`, `_ui_regions`
