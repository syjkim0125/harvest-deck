# CI and preview workflow
- Draft PR: focused preview workflow; pinned Godot cache, bounded import/test processes, real Chromium title + six-scene opening smoke. No production deploy.
- Ready for review: full M1 regressions plus focused preview. Main pushes retain full suite and Pages deployment only after build success.
- A successful focused run publishes the real exported web bundle as a 14-day Actions artifact. It is not a public live preview URL. Extract and serve over HTTP locally. Separate online staging requires a configured hosting target; do not overwrite production Pages for draft previews.
- Failed runs retain diagnostic logs and captures. The currently stuck legacy import step cannot be inspected until logs become available; the updated workflows impose per-process and per-job deadlines.
- Other game features can add targeted suites to focused CI. Do not delete existing full regression tests.
