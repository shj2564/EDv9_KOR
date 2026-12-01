# EDv9_KOR — PROJECT STATE (CANONICAL)

최종 대조: **2026-12-02 KST**  
범위: EasyDrv9/EDv9 한국어 CLEAN OFFLINE / No-Residue. **실행 파일과 ISO 최신 배포 기준의 세부 소유자**는 [2026-11-26 최종 릴리스 검증 문서](EDv9_26v5_POPUPS_ISO_GUARD_FINAL_20261126.md)이며, 이 문서는 프로젝트의 작업 정책, 현재 상태, 위험, 근거 문서로 연결하는 **기술 상태 라우터**다.

> 과거 2026-10-01 시점 전체 기술 상태 원문은 [기록 보존본](PROJECT_STATE_HISTORY_THROUGH_20261001.md)에 그대로 남아 있다. 본 파일에서 '최종'은 달력상 최신 파일명만을 뜻하지 않으며 반드시 해시와 실제 검증 근거로 결정한다.

## 1. 프로젝트 식별과 보존 원칙

- 공식 GitHub 저장소: **[shj2564/EDv9_KOR](https://github.com/shj2564/EDv9_KOR)**.
- 최종 기반: EDv9 **26v5 / 내부 9.0.2609.20009**, 한국어 한글화/CLEAN OFFLINE/No-Residue/설정값 저장. 26v4는 비교·팝업 소스 및 롤백용 원본.
- 유지 기능: DAT 로딩·검증, HWID/장치 스캔·매칭, 7-Zip/WIM/INF 설치, 드라이버 패키지 마운트/압축해제, `UnmountDrv`, 재시작/완료/정상 정리, 사용자 설정 영구 저장.
- 비활성화 목적: SoftInst/wget/inst.cmd/inst.vbs 및 ITSK/123/2345/360 계열의 불필요한 **온라인 후처리**, Edge 홈페이지/시작 URL/프로필 변경. 원본을 악성코드·백도어라고 단정하지 않는다.
- 정리 정책: 프로그램이 **새로 만든** `C:\Drivers`만 안전 조건 충족 시 제거. 기존 사용자 폴더와 RunOnce `UnmountDrv` 대기는 보존.
- 원본/완성본 불변; 새 기능은 별도 후보에서 테스트 후 최종본 승격. 대용량 ISO/드라이버 DB/WIM과 제3자 원본은 Git 히스토리에 직접 올리지 않는다. 소스, 검증, 해시, 사용설명은 GitHub.
- 사용자 요구: 26v4 원본 팝업의 디자인·텍스트(버전명 26v5로 교정), 실행파일 자체에 ISO 전체 무결성 검사; 별도 보정기/런처 없이 단일 네이티브 EXE. ISO를 다시 저장·수정하거나 내부 파일을 교체했으면 **실행 차단**.
- OS: Windows x64. 실행 환경과 드라이버 설치 결과는 PC마다 다르므로 사전·사후 검증 구분. 한글 UI의 문구 잘림·누락도 기존 번역과 실제 프로그램 기준으로 검토.

## 2. 현재 정식 배포 — 2026-11-26 ISO Guard (최신 확인)

**정식 배포물:** `EDv9_26v5_KO_CLEAN_ISO_GUARD_FINAL_20261126.iso`  
위치(SoNG-HoME Windows): `D:\SoNG-HoME_Admin\SoNG_Admin\Downloads\EDv9_26v5_KO_CLEAN_ISO_GUARD_FINAL_20261126.iso`.

| 세부 항목 | 검증된 2026-11-26 파일 |
|---|---|
| ISO 크기 | **11,954,364,416 bytes** |
| ISO SHA-256 (배포 파일 그대로) | `5BBC9660344BC655D0255DE0DADE2B365C1D0FFE598144B18D6DBD0189C10803` |
| EXE 이름 | `EDv9_x64_KO_CLEAN.exe` |
| EXE 크기 | **25,555,480 bytes** |
| EXE SHA-256 | `E43E8EEFBB03E6B85621B9A472A7EFF4679CF23952C710876558D84F849CBE12` |
| DAT SHA-256 | `A713503A6D7FD6F1DAB450AB8CE5DC01B06550D0E7B5DCF5D17D54BAB8F7373D` |
| INI SHA-256 | `608E193A2B03A13C4F657F89A15B43CC40437906901DF8623B21FBA18775CCF2` |
| `Drivers/@version` SHA-256 | `3C6923B48808D1B04B1280B447B7053F5CC8987EDCF1714B0FA1C83F422B633F` |
| 내부 검증용 정규화 ISO SHA-256 | `B614C5B41726545BC49BEFF71807E64A59518DEC417A4B06E190932A79D50166` |
| 구조 | **UDF 1.02**, 볼륨 `EDv9_26v5_KO`, 파일 **106개**, ISO 내부 EXE **1개** |

ISO 루트에 허용된 항목은 `EDv9_x64_KO_CLEAN.exe`, `EDv9_x64.ini`, `EDv9_v9.0.2609.20009.dat`, `Drivers/` 네 개뿐이다. 원본 `EDv9_x64.exe`를 함께 넣지 않는다.

**사용법:** ISO를 Windows에 마운트 → 가상 DVD 내부의 `EDv9_x64_KO_CLEAN.exe`를 관리자 권한으로 실행 → ISO 전체 무결성 검사 → 제작자 및 CLEAN OFFLINE 안내 팝업 → 드라이버 검색/설치. EXE만 밖으로 복사해 실행하는 것은 차단되는 **의도된 설계**다.

**무결성 기법:** Win32 마운트 CD-ROM 원시 데이터를 BCrypt SHA-256으로 전체 읽기. EXE 자체 내 봉인 레코드 `EDV9_ISO_SEAL_V1`의 해시 슬롯 64바이트를 정규화해 자기참조를 해소하며 ISO 전체 구조/데이터 비교. 단, 검사 코드까지 재작성·재봉인하는 고급 변조에 대한 공인 서명 수준의 출처 인증은 제공하지 않는다.

## 3. 검증되어 있는 동작과 미검증 사항

### 직접 관찰한 QA (2026-11-25 밤~26일 새벽 KST)
- 네트워크 분리된 Windows 11 Hyper-V VM `EDv9_26v5_ISO_GUARD_QA_20261125`.
- **정상 1126 ISO:** UAC 승인 → `EDv9 26v5 한글패치 V1.0` 제작자 안내 → `EDv9 26v5 CLEAN OFFLINE 보안 안내` → 메인 화면 진입 PASS.
- **변조 ISO:** `EDv9_x64.ini` UDF 데이터의 바이트 위치 868,372에서 `0x0A → 0x0B`, ISO 크기 불변. 정적 ISO SHA 불일치 및 VM 실행시 `EDv9 26v5 ISO 무결성 오류`, 오류 코드 **10**으로 **팝업 전 중단** PASS.
- QA 자동화 로그: 정상 `FINAL PASS=True CREATOR=True SECURITY=True GUARD_DENIED=False MAIN=True`; 변조 `FINAL PASS=True CREATOR=False SECURITY=False GUARD_DENIED=True MAIN=False`; 양쪽 종료코드 0.
- ISO 마운트 내 EXE/DAT/INI/`@version` 해시와 작업 디렉터리 원본 대조 PASS. 106개 내부 파일 및 EXE 1개 검증 PASS. 시험 후 VM Off.
- **미검증:** 이 특정 1126 Guard판에서 실제 드라이버 설치·완료까지 전 과정 재시행, Windows 10/다른 하드웨어 전체 호환성, 모든 종류의 ISO 재패키징 및 가드 코드 역패치 시나리오. 이전 26v5 SettingsSave/CLEAN 경로는 코드 보존 및 과거 실사용 테스트에 근거하며 1126에서 재검증했다고 단정하지 않는다.

### 이전 검증 및 변경 이력 요약
- **26v4 한글 CLEAN 팝업 기준 EXE** `EDv9_x64_Ko.exe`, SHA-256 `2A36250601AB18CCC62B563744A69715F6D10C37B5B1B9CEB7E9E9AD96710A52`. 제작자/보안 팝업 두 개 원본을 26v5에 이식함. 26v4 정적 검증/블로그 원고/정리 자료는 Library `/EDv9_한글패치/` 등에 보관.
- **26v5 원본** `9.0.2609.20009`, DAT `A713503A...`. 26v4 → 26v5 AutoIt EA06 및 XQS 분석·문자열 이식, CLEAN 원하지 않는 후처리 neutralization, `UnmountDrv` 경로 유지. 과거 전문: [26v4→26v5 비교](EDv9_26v4_TO_26v5_DIFF_TRACKING.md), [26v5 정적 검증](EDv9_26v5_KOREAN_CLEAN_STATIC_VERIFICATION.md).
- **2026-09-30 CLEAN/No-Residue 완성본:** 다중 PC 드라이버 설치·완료 및 잔여 제거 통과 보고. [런타임](EDv9_26v5_FINAL_RUNTIME_20260930.md).
- **2026-10-01 SettingsSave FINAL:** `EDv9_x64_KO_CLEAN.exe` SHA-256 `12170E691631F202954E6FE6E19BC22B0C9F44571BB7FC9465FA9314254F41CA` / 22,985,240 bytes; ISO `EDv9_26v5_KO_CLEAN_FINAL.iso`, SHA-256 `6AD8DC770FDDB2E27782131B6A2AB4F48C66BB66416C51AE8856EE549C96B536` / 11,951,794,176 bytes. 설정 저장 `HKCU\Software\SoNG\EDv9_KOR`의 `Extract`, `NeedReboot` (REG_DWORD). 구버전은 **이력/롤백용**, 새 ISO 최신판과 혼동 금지. [해당 릴리스 상세](EDv9_26v5_FINAL_SETTINGS_SAVE_RELEASE_20261001.md).
- **2026-11-25 ISO Guard 중간 승인 기록:** `EDv9_26v5_ISO_GUARD_FINAL_20261125.iso` SHA-256 `690B9F60...`, EXE `A4ACB5...`; 당시 실가동 VM PASS 기록이 있으나 **1126 새 독립 재빌드가 현재 최종**. [11/25 원본 QA 근거](EDv9_26v5_ISO_GUARD_FINAL_20261125.md).

## 4. 재현 소스·검증·자료 라우트

- [현재 최종판 해시와 ISO QA 상세](EDv9_26v5_POPUPS_ISO_GUARD_FINAL_20261126.md) — 최신 릴리스의 **해시·크기·배포 경로·QA 증거 소유자**.
- `tools/26v5/build_26v5_raw_iso_seal.py` — 네이티브 SCRIPT·RAW ISO 빌드, 봉인 슬롯·전체 정규화 해시, 재검사 로직.
- `tools/26v5/edv9_native_iso_guard.au3` — 실제 네이티브 ISO Guard 모듈.
- `tools/26v5/edv9_iso_guard_vm_qa.au3` — VM QA 경로.
- `tools/26v5/add_settings_persistence.py`, `add_drivers_cleanup.py`, `build_26v5_clean.py` — 이전 CLEAN/No-Residue/설정 저장 코드.
- `tools/26v5/make_final_iso_v4.ps1` — 10/01 SettingsSave ISO 재현용. **1126 Guard 배포용 봉인 과정과 동일하다고 간주 금지.**
- ISO 작업/QA 원본(기록된 경로): `D:\SoNG-HoME_Admin\SoNG_Admin\Downloads\EDv9_26v5_ISO_GUARD_WORK_20261125` 및 `VM_QA/`. 실제 PC 작업 시 각 경로/파일/해시 확인.
- Library `/EDv9_한글패치/`: 26v4 EXE·OneClick, 26v5 중간 EXE·SettingsSave ZIP·ISO 빌더, 설명 이미지/문서 등이 보관. **Library의 `EDv9_x64_KO_CLEAN.exe`는 10/01의 22,985,240 bytes 중간 최종본**이므로 1126 ISO 내부의 25,555,480 bytes 실행파일과 혼동 금지.
- 블로그: https://blog.naver.com/shj2564/224426811365 (게시글/안내). GitHub README는 고정 사용 안내와 최신판 링크 라우터로 사용한다.
- ES5P(Easy Sysprep 5 Plus 26S1) 개발은 **[shj2564/Easy_Sysprep](https://github.com/shj2564/Easy_Sysprep)**의 별도 기술 도메인. EDv9와 EXE/DAT/ISO/검증 결과를 서로 혼용하지 않는다. 이 프로젝트 공간의 관련 채팅에 포함되지만 상세 상태의 기준은 해당 저장소/기억이다.

## 5. 기억·인수인계 및 증거 범위

- 근거: 이 프로젝트의 26v4/26v5 대화에서 확보된 사용자 요구, 프로젝트에 남은 대화 요약, GitHub 실제 파일, Library `/EDv9_한글패치/` 목록, 2026-11-26 당시 작업/VM QA 결과.
- **모든 과거 채팅방 원문을 도구로 일괄 내보내거나 전수 열람하지는 못했다(INCOMPLETE EVIDENCE).** 현재 확인 가능한 정보와 근거를 구조화한 것이며 원문 채팅 자체를 백업했다고 주장하지 않는다.
- 이후 작업은 이 파일 → 릴리스/기능 소유 문서 → 실제 바이너리·로그/빌드 환경 순으로 확인한다. 새로운 확정 사실 발생 시 **이 파일 또는 해당 상세 소유자 문서를 제자리 갱신**한다. 새 날짜별 '최신 기억'을 계속 늘리지 않는다.
- 기존 배포 ISO나 사용자 Library 원본은 이 기억 정리 과정에서 수정/삭제하지 않는다.
