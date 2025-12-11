# Keymaps Zig Cheat Sheet

Leader: `<Space>`

## General
- `<leader>pv` — Open netrw file explorer.

## Visual Mode
- `J` / `K` — Move highlighted lines down / up and re-indent.

## Zig workflow
- `<leader>zb` — Run zig build.
- `<leader>zr` — Run zig build run.
- `<leader>zt` — Run zig build test.
- `<leader>zf` — Run zig test <current-file> (falls back to zig test . if buffer is unnamed).

## Notes
- LazyVim default keymaps also apply; see lazyvim/config/keymaps.lua for the full built-in list.
