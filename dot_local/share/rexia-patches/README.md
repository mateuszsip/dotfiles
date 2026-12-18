# rexia local tweaks

The checkout at `~/src/rexia` is a fork: **https://github.com/mateuszsip/rexia**,
branch `local-tweaks`, five commits ahead of `hackrdotsh/rexia` (`upstream`).
Rebased onto upstream/main of 2026-12-18 (v0.7.1 — includes PR #6,
`com.superlogical.terminal.set_theme`, which pushes the client's theme to the
rex server so programs see the right colors; a rex server update silently
reverts panes to the server's built-in palette without it).

A fresh Linux machine sets itself up: `run_once_after_install-rexia.sh.tmpl`
clones the fork, installs the pinned Zig 0.17.1 and builds the binary on
first `chezmoi apply` (idempotent — a no-op where those already exist).

The `.patch` files here are generated from those commits (a portable offline
copy — the fork is canonical). Regenerate after adding a tweak:

    git -C ~/src/rexia format-patch upstream/main..local-tweaks \
      -o ~/.local/share/rexia-patches/

## Update and rebuild

    git -C ~/src/rexia pull --rebase upstream main
    cd ~/src/rexia && PATH="$HOME/.local/opt/zig-0.17.1:$PATH" cargo build --release --locked

Zig 0.17 lives at `~/.local/opt/zig-0.17.1` (no system package; the flake's
pin matches it). Since v0.7 the renderer is gpui-pre-wgpu; upstream's nix
runtime libraries list vulkan-loader, but the client runs fine on this
machine's plain mesa setup without it.

## The four tweaks

1. **actions** — `client.host.next` / `client.host.previous` cycle hosts;
   bound in `~/.config/rex/init.lua` to ctrl+alt+shift+j/; (and arrows).
2. **sidebar** — activity marks hug the row's right edge: the session-row
   hover +/× and the selected tab's close button overlay the row absolutely
   and reveal by visibility only (a display toggle panics GPUI between its
   layout and paint passes — "must call prepaint before paint", fixed after
   it crashed on hover). Upstream split the sidebar out of `workspace/mod.rs`
   into `sidebar_tree.rs`; the tweaks now live there.
3. **clipboard** — programs read the clipboard through the terminal (OSC 52
   read queries, `ESC ] 52 ; c ; ?`), which the VT parses but never reports:
   the client scans raw pane output for the query, split chunks included, and
   answers with the system clipboard through `com.superlogical.terminal.write`,
   so `p` inside nvim pastes from it the way wl-paste does in ghostty. As in
   Kitty and WezTerm, any program in a streamed pane can read the clipboard
   this way; ghostty gates the same thing behind clipboard-read. (OSC 52
   *writes* go through upstream's own support now — no local patch needed.)
4. **activity** — a child record that shows exactly what the root shows is
   one row. opencode reports OSC 7501 as a root summary plus one child per
   pending session, identical while a single session runs, so the Activity
   list showed two rows for one opencode pane. The protocol says the
   terminal decides which to show: a child matching the root's state, kind,
   app, title and message is skipped in `row_records`; a child that says
   something different (a blocked subagent, a finished session's Done) still
   gets its own row.

Two older tweaks were dropped in the 0.7.x rebase, both absorbed upstream:
the active-tab fill (upstream now fills active tabs with a neutral overlay
rather than the accent — the tweak's exact intent) and OSC 52 writes
(upstream collects them into `PaneModel.clipboard` and `sync_clipboard`
writes them focus-gated — better than the local patch, which wrote even
from unfocused panes).
