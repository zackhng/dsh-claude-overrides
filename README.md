# DSH Claude-desktop overrides

Settings that make the DeepSeek Harness **desktop** conversation UI behave like Claude desktop:
turns fold, reasoning stays collapsed, and assistant answers stay visible.

## Apply on a PC

1. Install DSH Desktop and `dsh-claude-style` in the desktop profile (`%USERPROFILE%\.dsh\profiles\desktop`).
2. Run:
   ```
   powershell -ExecutionPolicy Bypass -File apply-overrides.ps1
   ```
   Add `-DryRun` to preview. Add `-ProfileDir "<path>"` for a non-default profile location.
3. Restart DSH Desktop.

## What it changes

| File | Change |
| --- | --- |
| `profiles\desktop\cordis.patch.yml` | `ui-chat`: `transcriptView` → `compact`, `foldedReplies` → `all`, `collapseTiming` → `completion` |
| `profiles\desktop\node_modules\dsh-claude-style\lib\client.js` | `reasoningDisplay` default `stepped` → `collapsed` |

Each changed file is backed up next to the original as `*.bak-<timestamp>`.

## Caveats

- Re-run the script after any DSH or `dsh-claude-style` update. Reinstalls overwrite `node_modules`.
- The `client.js` edit targets one minified identifier pattern. If it doesn't match a new version, the script reports it and skips.
- Settings you've saved in DSH's Settings UI override these defaults.
- The web profile (`profiles\web`) is not covered.
