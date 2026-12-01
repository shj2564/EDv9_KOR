# EDv9_한글패치 프로젝트 — 확인 가능한 대화·자료 색인

업데이트: **2026-12-02 KST**  
역할: 프로젝트 채팅과 실제 저장된 산출물·기술 문서 간 **검색/연결 인덱스(REFERENCE)**. 현재 유효한 기술 상태는 [PROJECT_STATE.md](PROJECT_STATE.md), 최신 릴리스의 해시·QA는 [1126 FINAL 검증](EDv9_26v5_POPUPS_ISO_GUARD_FINAL_20261126.md)이 기준이다.

> **범위 주의:** ChatGPT 모든 채팅방의 원문 목록과 원문 자체를 일괄 추출하지 못했다. 사용자가 제공한 대화·과거 대화 검색 결과, 이번 프로젝트의 대화 맥락, GitHub 저장소 및 Library 파일 목록에서 확인된 자료를 색인했다. 이름과 날짜가 불확실한 채팅방은 생성하지 않았다. 사용자 채팅/첨부 원문을 복제·백업한 문서가 아니다.

## A. EDv9 26v4 — 한글 CLEAN, 원본 팝업, 배포 (2026-08~09)

주요 논의: 원본 `EDv9_26v4.s7z`/ISO·AutoIt EA06 분석, 중국어 UI 한글화, 고정된 원본 26v4 실행 파일 이름 `EDv9_x64_Ko.exe`, 외부 후처리 코드 제거, 브라우저 설정 변경 차단, UnmountDrv 보존, 기존 사용자 `C:\Drivers` 보호, 설치 후 안전 정리, 제작자 및 CLEAN 안내 팝업 두 개, 출력 ISO 원클릭 구성.

확인된 기준 EXE: `EDv9_x64_Ko.exe` SHA-256 `2A36250601AB18CCC62B563744A69715F6D10C37B5B1B9CEB7E9E9AD96710A52`. Windows 실행 확인과 별도 검증 기록이 있으며, 그 뒤 26v5로 발전함.

자료 라우트:
- Library `/EDv9_한글패치/EDv9_x64_Ko.exe`
- Library `/EDv9_한글패치/EDv9_26v4_FINAL_V1.0_Make_ISO_OneClick_COMPLETION_HOTFIX.cmd`
- Library `/EDv9_한글패치/EDv9_26v4_TO_26v5_DIFF_TRACKING.md`
- Library `/EDv9_한글패치/`의 26v4 한글화 스크린샷/블로그 게시용 원고
- GitHub `docs/EDv9_26v4_TO_26v5_DIFF_TRACKING.md`

## B. EDv9 26v5 — CLEAN/No-Residue (2026-09-29~30)

주요 논의: 26v5 원본 `EDv9_26v5.zip`, 버전 `9.0.2609.20009`, AutoIt Script 24,031라인·XQS 4,940 항목, 26v4 설정/번역 매핑, DAT 바인딩·HWID·설치 경로/정상 재부팅 유지, SoftInst·wget·ITSK·Edge 후처리 중화. Windows 실제 테스트에서 드라이버 검색/설치/완료·CLEAN 잔여 제거, 여러 PC에서 정상 작동 보고.

- [26v5 정적 검증](EDv9_26v5_KOREAN_CLEAN_STATIC_VERIFICATION.md)
- [26v5 Windows 런타임](EDv9_26v5_WINDOWS_RUNTIME_20260930.md)
- [26v5 CLEAN 최종 런타임](EDv9_26v5_FINAL_RUNTIME_20260930.md)
- [C:\Drivers 안전 정리](EDv9_26v5_DRIVERS_CLEANUP_HOTFIX_STATIC_VERIFICATION.md)
- `tools/26v5/build_26v5_clean.py`, `add_drivers_cleanup.py`, `verify_26v5_clean.py`.

## C. EDv9 26v5 — SettingsSave (2026-10-01)

주요 논의: 설정을 프로그램 종료/재실행 후에도 유지, `Extract` 및 `NeedReboot` 레지스트리 저장, Windows 경로는 자동 감지, CLI 옵션 우선순위 유지, 메인 프로그램에서 스캔/드라이버 목록 정상, 기존 CLEAN·설치 코드는 바이트 동일 보존. ISO 106파일 UDF 빌드.

10/01 ISO(당시 최종, 1126보다 **이전**): `EDv9_26v5_KO_CLEAN_FINAL.iso`, SHA-256 `6AD8DC770FDDB2E27782131B6A2AB4F48C66BB66416C51AE8856EE549C96B536`.

- [SettingsSave 기술 기준](EDv9_26v5_FINAL_SETTINGS_SAVE_RELEASE_20261001.md)
- [실제 설정값 저장 QA](EDv9_26v5_SETTINGS_PERSISTENCE_RUNTIME_20261001.md)
- [초기 ISO 빌드 기준](EDv9_26v5_FINAL_ISO_BUILD.md)
- Library `/EDv9_한글패치/EDv9_26v5_KO_CLEAN_SettingsSave_FINAL.zip` 및 `EDv9_x64_KO_CLEAN.exe`는 **이전 버전**.
- 기존 `README.md`의 10/01 릴리스 정보는 회귀/롤백 참고.

## D. EDv9 26v5 — 26v4 팝업 이식 + ISO 변조 차단 (2026-11-25~26)

주요 대화 요청: `26v5 최종판 EXE에 26v4 팝업 그대로 복원`, `ISO 또는 내부 파일 변경 시 실행 차단`, `1126이 최신인지 확인`, `ISO/EXE SHA-256 및 전체 크기 제공`.

- [1126 최종 릴리스/해시/QA](EDv9_26v5_POPUPS_ISO_GUARD_FINAL_20261126.md) — **해당 기능의 상세 소유 문서**.
- [1125 빌드/해시/QA 이력](EDv9_26v5_ISO_GUARD_FINAL_20261125.md) — 이전 산출물, 현재 최신판 아님.
- `tools/26v5/edv9_native_iso_guard.au3`, `build_26v5_raw_iso_seal.py`, `edv9_iso_guard_vm_qa.au3`.
- 원격 Windows 기준 실제 파일 경로: `D:\SoNG-HoME_Admin\SoNG_Admin\Downloads\EDv9_26v5_KO_CLEAN_ISO_GUARD_FINAL_20261126.iso`, SHA 동명 `.iso.sha256.txt`, 한글 README.
- 작업/테스트 증거: `D:\SoNG-HoME_Admin\SoNG_Admin\Downloads\EDv9_26v5_ISO_GUARD_WORK_20261125\VM_QA`.
- 격리 VM Windows11: 정상 팝업 2개 + 메인 PASS, 동일 크기 ISO 한 바이트 수정 시 오류 코드 10으로 차단 PASS. 변경된 실행파일로 실제 드라이버 설치 전체 과정은 미검증.

## E. 같은 프로젝트 대화에 포함된 ES5P 작업 — **별도 개발 영역**

여기서 ES5P는 Easy Sysprep 5 Plus 26S1. EDv9의 EXE/ISO/Drivers 제품과 구분해야 한다. 공식 저장소: [shj2564/Easy_Sysprep](https://github.com/shj2564/Easy_Sysprep).

확인된 대화 주제: 'ES5P_26s 분석 및 한글화', 'Stage253 검증 현황', '배포판 VM 검증', 관리자 내장 `Administrator`(SID-500) 무인 설치 및 1차 봉인 화면 메뉴 추가. 사용자 확정 위치: `OOBE에서 사용권 계약 자동 동의` **바로 아래 줄**. 별도 외부 XML/보정기 대신 네이티브 앱 안에서 처리 요청.

- Stage483 **기존 검증판**은 정상 한글 봉인/WinPE/백업·No-Residue 릴리스로 보존되어야 함; 2026-10-30 최종 아카이브 및 [11/01 인수인계](https://github.com/shj2564/Easy_Sysprep/blob/main/docs/FINAL_RELEASE_HANDOFF_20261101.md).
- Stage485 모의 메뉴 QA PASS, Stage486 별도 XML 병합 단위 QA PASS. 이는 **실제 배포 기능 PASS와 다름**.
- Stage488 후보 정적 빌드 및 일부 런타임 실패, Stage491/492 작업 로그에서 데이터 로딩 오류 코드 2 캡처 보고. 신형 관리자 무인 설치 배포본은 **완성·실작동 검증을 확인하지 못함**. [Stage488 QA](https://github.com/shj2564/Easy_Sysprep/blob/main/qa/STAGE488_NATIVE_ADMIN_CANDIDATE_RELEASE_GATE_20261103.md).
- 상세 구현 사실·안전 기준은 ES5P 저장소에서 별도로 보존/갱신하고, EDv9 문서에 ES5P 기능을 섞어 쓰지 않는다.

## F. Library 폴더 전수 자료 인벤토리

[ChatGPT Library 자료 파일명·크기·항목 ID 전수 목록](LIBRARY_ASSET_INVENTORY.md) — 2026-12-02 기준 폴더 목록 조회 42개, **내용 검증이 아닌 REFERENCE 탐색용**. 실제 최신 EXE/ISO 판단은 1126 최종 QA 문서 기준.

## F. 자료 보존 정책 및 범위

- Library `/EDv9_한글패치/`에서 2026-12-02 목록 조회 기준 **40개 항목** 확인(스크린샷, 26v4/26v5 EXE, ZIP, 패처, ISO 빌더 등). **최신 1126 ISO가 Library에 직접 올라가 있다는 증거는 없음**; 현재 확정 원본 위치는 SoNG-HoME 로컬 경로와 GitHub의 QA/해시 기록.
- 1126 및 10/01 비교를 위해 예전 EXE/기록을 **자동 삭제하거나 최신 파일로 덮어쓰지 않음**.
- EDv9 관련 공개 블로그: https://blog.naver.com/shj2564/224426811365. 출처·게시시점은 참고자료이며 현재 배포본의 해시를 대체하지 않음.
- 2026-10-01 당시 `docs/PROJECT_STATE.md` 전문은 [ARCHIVE](PROJECT_STATE_HISTORY_THROUGH_20261001.md)로 보존. 현재 작업 기준은 [PROJECT_STATE.md](PROJECT_STATE.md).
- 이 색인은 채팅 원문을 전수 백업하거나 소프트웨어 최신 버전을 새로 다운로드/설치한 결과가 아니다. 추가 자료 발견 시 기존 색인/상태 문서를 같은 위치에서 수정한다.
