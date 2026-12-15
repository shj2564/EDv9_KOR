# EDv9 26v6 DAT factor isolation — 2026-12-15 09:34 KST

Same offline guest, DAT, INI and Drivers. Original under canonical EDv9_x64.exe: scan progress observed. Byte-identical original under renamed UI candidate filename: UI error 4. UI-only candidate under renamed and canonical filename: UI error 4 in both cases. Original restored to canonical filename: scan 18% observed then main window, no error 4. RC02 diagnostic: internal vendor validation error 4. Exact filename-dependent internal branch not independently instrumented. No driver installation performed.

PE comparison: original, UI_TEST01, RC01 and RC02 shared .text/.rdata/.data/.pdata/.reloc hashes equal; .rsrc changed; additional sections in candidates. UI_TEST01 changed only four XQS resources; original SCRIPT resource remained identical. Error reproduced before CLEAN and ISO guard changes. Original DAT unchanged. Vendor compatibility remains unresolved; no final release promotion.

NAS DAT_FACTOR_TEST_20261215: two JSON reports and six screenshots individually SHA-256 verified. Original host EXE hash unchanged: 65F7A667F3B15BC60F7E13099775B24D3BDD6EB0384E2386C0D04D5D48C49BD4. QA VM powered off; business VM untouched.
