# EDv9 26v6 V1.0 성능 개선 통합 검증 (2026-12-21)
상태: PERFORMANCE_QA / 정식 배포 전 검증용. 기존 FINAL V1.0 보호, 교체하지 않음.
기준 ISO/EXE: 896D77DED5C65227441E168FF39D38CAB5E1CA32E90764BF5B7B7CAF489BD9DE / 89154BFBCCD48DC3E84714E44EF4CA5473622C9C35C1C8641989EC9A5C6F5A77.
개선 파일: EDv9_26v6_KO_CLEAN_PERFORMANCE_QA.iso; 12315166720 bytes; SHA-256 5000030A6CCF67B667C4ECC11B6CC0E1BBE93EF05F299869968FE6A88960B224; EXE 20503576 bytes SHA-256 66533255912489852D3107FC8E9CFF2C4BA2382A24F6896F364F7A2686B31A8E.
정규화 SHA-256 B275885379C89D9948D490F745B7D8605059359AF7FAF71059693A7135E0203D; 해시 필드 오프셋 21358857. 기존 원본/정식판 수정 없음.

## 구현 및 검증
- 4MiB 두 버퍼, Win32 overlapped ReadFile/GetOverlappedResult와 순서대로 BCrypt SHA-256. 다음 블록을 먼저 읽기 요청하여 해시 처리와 겹침. 검증 생략/캐시 통과 없음. 오류 시 pending I/O 취소 및 완료 대기, 기존 동기식 전체 검사 호환 경로 보존. 무결성 불일치 및 추가 데이터 검출은 실패. 호환 경로 자체의 별도 실행 시험은 미실시.
- C# x64 진단 SYNC 8.852/8.909초, PIPE 5.504/5.497초, 38.1% 시간 단축. 동일 V1.0 전체 12315154432 bytes 및 정규화 SHA-256 일치. ABBA 연속 실행, 냉/온 캐시 분리 미시험.
- AutoIt 3.3.18.0 공식 포터블 서명 Valid; 구문 오류/경고 0. 개선 AutoIt 독립 검사 5.689초 성공, 잘못된 해시 ERR=10 확인. 기존 V1.0 24220 → 24392 토큰 라인, 기존 검사 79 → 251 라인; 기존 동기 검사 본문, 검사 외 토큰, 모든 SCRIPT 외 리소스 정확히 일치. NAS RC04 원본 후보 해시 확인 후 별도 빌드. UDF 106파일, 기존 비EXE 105파일 전체 SHA-256 대조 PASS; 봉인 후 ISO 마운트 재검증 106파일 PASS.
- CPU/NVMe 환경의 VM (Gen2, 4GB, 2 vCPU, NIC 0)에서 실제 제품 실행 시작~메인 창: baseline 11.133초, performance 6.738초(39.5% 단축), 후속 performance 7.359초. 진행창 표출~제작자 팝업: baseline 9.968초, performance 5.635초. 1회 직접 비교, 자동 팝업 처리, 캐시 영향 가능. 드라이버 검색 진행 및 25초 후 검색 완료 화면 확인, 정상 종료 코드 0. VM에는 표시된 설치 대상 없음; 실제 드라이버 설치/재부팅/잔여 정리/설정 변경 및 저장·외부 네트워크·HDD/USB/다른 시스템 호환성은 신판 미검증. 
- 실제 시험 ISO 사본 INI 1바이트 변경: 원래/변경 INI 해시 검증, VM에서 오류 코드 10 및 종료 코드 91, 메인 진입 안 됨. 스크린샷·로그 백업 후 변조 시험 ISO 삭제, DVD 해제 및 QA VM Off. 업무 VM Off/미변경. 
- 실컴 Mount-DiskImage: 기존 55.3/21.8/21.8ms, 개선 20.4/21.1/29.5ms; 106 UDF 파일. 마운트 병목 없음, 차이를 실질적인 마운트 개선으로 주장하지 않음.
- 소스 GitHub tools/26v6/performance (ba9ba4eb224602f6d93b8fb7c952bedac7e34a51). 로컬 D:\EDv9_26v6_KOR_20261213\EDv9_26v6\development\PERFORMANCE_20261221; NAS \\192.168.0.222\DeveloperMemory\EDv9_26v6_KOR_20261213\PERFORMANCE_QA_20261221. 소스, 빌드 EXE, 정상/변조 VM 로그 및 화면, 105파일 해시 목록, 검증 기록 NAS 복사 후 개별 해시 PASS. ISO NAS 복사 및 최종 해시 상태는 별도 저장 검증 항목 참조.

## 이후
기존 FINAL V1.0을 계속 정식 배포 기준 유지. 성능 개선 QA를 별도 내부 개발본으로 보존하고 실컴 설치·재부팅·Cleanup·설정·호환성 회귀 검증 후 정식 V1.1 등 사용자 지정 버전으로만 전환. 새 버전의 기존 승계 방침에 병렬 읽기 검사 기술을 검증 후보로 반영. 제작사 원본 서명 유효/공식 제작사 배포 주장 금지.
