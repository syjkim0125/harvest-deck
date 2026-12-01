# STEP 02 asset handoff
Runtime artwork paths: game/art/opening/op-01.webp through op-06.webp. All six clean plates were generated at 1672x941 and converted losslessly with decoded RGB pixel equality checked locally. The generated binaries are not in this code-only commit; import the exact prepared bundle before release. Do not use the baked-caption mockups. No true native 4K or portrait derivatives are claimed.
| scene | generation ID | WebP SHA-256 |
|---|---|---|
| OP-01 | 01e7de88-9969-4d4f-aa81-4a544f79ef6e | 88a6aace0d96c58f3e0620cde6e86a93e8071becdd070b695f4e5a22b6c8c359 |
| OP-02 | edfd8075-e0e8-439c-b4c6-c173e1946518 | 4cc1bb016c2de4746594fc82ca4584a01c8d1e0d55de81697cee59bbbf9db777 |
| OP-03 | 8899ecd2-9727-479c-a85e-498b8e44456d | 087e39980cd8e094afd5fc5cd338d952b1b4084cb1d5966abffb6e65cadd777b |
| OP-04 | f9bc6438-77d6-4405-8da0-be861ce673bf | 459526df6c9361dc126002daba453c4e23ab0e2052574141878daaf598743735 |
| OP-05 | 8e82da66-32aa-43a4-a8bd-a71b878240ef | c8dae0788eb2f598478ed84d9ec6ce238733e0571e21049974594f9ae1933f01 |
| OP-06 | bd505d50-b9ae-4162-924e-a4277a89978a | 9e90739c0b52283cebf03c86ee04edc7f3348c24b9696f091881beb8b74fa156 |
Total WebP bytes: 14144474. Web assets must be copied to build/web/opening; omit those six plates from initial PCK. Build-time font subset from pinned Noto Sans KR under SIL OFL; keep OFL alongside asset. Font fallback not accepted as final visual QA. Run source preparation, Godot import, tests/test_opening.gd, browser playback (ko/en, full sequence, skip, unsupported/muted TTS, resize and save-protection) and confirm exact deployed commit. PR #41 must be reconciled before merge.
