# EasyDrv9 (EDv9) 26v5 한글판 — SoNG Korean CLEAN OFFLINE

**EasyDrv9 한글화 · 만능드라이버9 한국어판 · EDv9 26v5 Korean CLEAN OFFLINE / No-Residue**

> **[제작자 SoNG 공식 블로그 — EasyDrv9 26v5 한글판 소개와 사용 방법](https://blog.naver.com/shj2564/224426811365)**  
> 처음 사용하시는 분은 블로그의 설명을 먼저 확인해 주세요.

EasyDrv9(万能驱动9, EDv9) 26v5의 한국어 UI를 제공하고, 드라이버 검색·매칭·설치의 핵심 기능을 유지하면서 광고성 후처리 및 불필요한 외부 연결을 줄이는 프로젝트입니다. 기능과 최종 결과물의 상세 검증 기록은 아래에 정리했습니다.

**English:** EasyDrv9 (EDv9 / 万能驱动9) v26v5 Korean localization by SoNG. Focus: Korean UI, offline driver installation workflows, removal of unwanted browser changes and clean-up residue. The [author's Korean blog post and user guide](https://blog.naver.com/shj2564/224426811365) explains the localized edition.

**검색 키워드 / Keywords:** EasyDrv9 한글판, EDv9 한국어판, 만능드라이버9 한글, EasyDrv9 26v5 Korean, 万能驱动9 韩国语, 오프라인 드라이버 설치, CLEAN OFFLINE

**[EasyDrv9 26v5 한글판 소개·검증 가이드 / Korean & English Guide](docs/EasyDrv9_26v5_Korean_Guide.md)** — 프로젝트 설명과 해시 검증 정보.

**[사용자 문의·사용 후기 및 오류 제보 / Public Q&A](https://github.com/shj2564/EDv9_KOR/issues/1)** — 한글판 관련 질문과 설치 경험을 공개적으로 공유할 수 있습니다.

---

# EDv9_KOR

EDv9 / 万能驱动9 한국어 CLEAN OFFLINE 패치 프로젝트입니다.

## 목표

- 전체 UI 한국어화
- 긴 한글 문구 자연스럽게 축약
- 드라이버 검색/매칭/설치 기능 유지
- Edge/브라우저 설정 변경 제거
- SoftInst / wget / inst.cmd / inst.vbs 제거
- ITSK 외부 통신 및 중국 포털 후처리 제거
- UnmountDrv 등 정상 드라이버 정리 기능 유지
- 설치 후 찌꺼기 없는 No-Residue 구조
- 설정값 영구 저장 지원
- 최종 배포는 가능한 한 원클릭 패처 1개

핵심 원칙:

> 오프라인 드라이버 설치 기능만 남긴 한국어 CLEAN 버전

## 현재 기준

현재 기준 작업선은 EDv9 26v5 / 9.0.2609.20009 Korean CLEAN OFFLINE No-Residue입니다.

대용량 원본 드라이버 패키지와 제3자 저작물은 Git 히스토리에 직접 포함하지 않습니다. 저장소에는 분석 기록, 해시, 패치 로직, 재현 가능한 빌드/검증 자료를 중심으로 관리합니다.

현재 작업 상태는 [docs/PROJECT_STATE.md](docs/PROJECT_STATE.md)를 참고하세요.

## 현재 최신 검증 배포 — 2026-11-26 ISO Guard

**EDv9 26v5 / 9.0.2609.20009 Korean CLEAN OFFLINE No-Residue + Settings Persistence + 26v4 안내 팝업 + RAW ISO 전체 무결성 검사**.

- 배포 ISO: `EDv9_26v5_KO_CLEAN_ISO_GUARD_FINAL_20261126.iso`
- ISO 크기: **11,954,364,416 bytes** / SHA-256: `5BBC9660344BC655D0255DE0DADE2B365C1D0FFE598144B18D6DBD0189C10803`
- ISO 내부 EXE: `EDv9_x64_KO_CLEAN.exe` / **25,555,480 bytes** / SHA-256: `E43E8EEFBB03E6B85621B9A472A7EFF4679CF23952C710876558D84F849CBE12`
- 26v4 제작자 안내 + CLEAN OFFLINE 보안 안내 팝업 재현, ISO 정상 실행·1바이트 변조 차단 모두 Windows 11 격리 VM 실동작 **PASS**.
- 사용: **ISO 마운트 → 가상 DVD 내부 EXE 관리자 실행**. ISO 밖으로 복사한 단독 EXE 실행과 변조 ISO는 차단되는 것이 정상 동작.
- 검사 범위의 한계: 1126에서 드라이버 설치 전 과정은 새로 실행하지 않음. SHA 자체 검사는 검사 코드 재작성까지 막는 디지털 서명 방어는 아님.

**[11월 26일 최신 ISO 해시·설치법·실동작 QA 상세](docs/EDv9_26v5_POPUPS_ISO_GUARD_FINAL_20261126.md)**

**[프로젝트 기준 상태·이전판과의 차이](docs/PROJECT_STATE.md)**

---

## 이전 확정 릴리스 — 2026-10-01 SettingsSave (보존/롤백용)

EDv9 26v5 / 9.0.2609.20009 Korean CLEAN OFFLINE No-Residue + Settings Persistence

- FINAL EXE SHA-256: `12170E691631F202954E6FE6E19BC22B0C9F44571BB7FC9465FA9314254F41CA`
- Settings persistence: Windows runtime PASS
- Driver package-mode persistence: Windows runtime PASS
- Scan / driver-list path: Windows runtime PASS
- Previous critical install/completion/cleanup paths: byte-identical preservation from multi-PC runtime-verified FINAL
- Blog / usage guide: https://blog.naver.com/shj2564/224426811365

### 당시 FINAL ISO (현재 최신판 아님)

- File: `EDv9_26v5_KO_CLEAN_FINAL.iso`
- SHA-256: `6AD8DC770FDDB2E27782131B6A2AB4F48C66BB66416C51AE8856EE549C96B536`
- Size: 11,951,794,176 bytes
- Filesystem: UDF 1.02
- Volume label: `EDv9_26v5_KO`
- Payload file count: 106
- Validation: PASS
- Build time: 2026-10-01 19:02:16 KST

The previous ISO hash `F660C0A32E98ECCDDBEABF744B9FB380807F8C42F34551773A19DCD1F33D8261` is obsolete and belongs to the earlier FINAL EXE. **2026-10-01 SettingsSave ISO 또한 2026-11-26 ISO Guard판보다 이전 버전임.**
