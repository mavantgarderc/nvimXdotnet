# Intro: Neovim + .NET on Linux

`nvimXdotnet` shows how to turn **Neovim** into a capable **.NET IDE** on Linux, with a focus on:

- C#, F#, VB.NET with **OmniSharp**
- Linux distros: **Arch / Ubuntu**
- A workflow parallel to:
  - `.NET SDK` setup from https://github.com/mavantgarderc/linuxXdotnet

Goals:

- Match the **everyday experience** of Visual Studio 2022:
  - IntelliSense
  - Go to definition
  - Find references
  - Rename symbols
  - Code actions (quick fixes)
  - Inlay hints (parameter / type hints)
  - Debugging (.NET Core)
  - Test running (`dotnet test`)

But with:

- Neovim’s speed + keyboard‑driven editing
- Plain text config (Lua)
- Reproducible setup via lazy.nvim + Mason

This repo provides:

- **Docs**: architecture, setup, and workflows.
- **Config modules**: example Neovim Lua for LSP, DAP, completion, tests.
- **Cheatsheets**: key mappings and commands you’ll actually use.

It assumes you already:

- Installed `.NET SDK` using `linuxXdotnet`.
- Are comfortable with basic Neovim usage and Lua copying.
