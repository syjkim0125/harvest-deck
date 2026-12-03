# New Journey replay
- Empty save: New Journey opens the approved six-scene cinematic.
- Existing valid save: New Journey -> Start New Journey / Back. Cancel leaves the active save untouched. The original save remains active throughout the cinematic, including reload/abandon before completion.
- On natural completion or hold-to-skip, archive only the exact previously confirmed save (SHA-256 check) to a unique sibling file; fresh flight uses a new world and saves immediately. Never overwrite an archive. A changed/new save blocks the transition. Roll back archive if scene change fails.
- Continue retains the active voyage and bypasses the opening. Archived files are retained in user storage; an archive selection/restore menu is not implemented in this patch. No new character-creation screen.
- Tests: existing save cancellation, archive integrity/rollback, first-time opening, existing-save replay and fresh-flight reload. Full release CI required before merge.
