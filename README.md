# Make

`make stow` - Stow all modules

`make unstow` - Unstow all modules

`make tree` - Print module overview

# Modules 

## Shared agent skills

`make stow` links every skill in `agents/.agents/skills/` into both `~/.agents/skills/` (discovered natively by Pi, Antigravity, Codex, etc.) and `~/.claude/skills/` (for Claude Code). Local unmanaged directories such as `~/.claude/skills/synced/` and third-party skills in `~/.agents/skills/` stay untouched and out of Git.

To add a skill, create `agents/.agents/skills/<name>/SKILL.md` and run `make stow`.

## Emacs

[Evil](https://github.com/emacs-evil/evil) config for Lisp development, plugins managed by [Elpaca](https://github.com/progfolio/elpaca)

## Fonts

Apple SF Mono fonts

## Ghostty

Simple config with Modus themes

## Neovim

Modus themes and a few extras, plugins managed with [Lazy](https://github.com/folke/lazy.nvim)

## Provision

Script for setting up new Linux machines, installs [Ghostty](https://ghostty.org/), [Brave](https://brave.com), and sets some keybindings

## SBCL 

A couple of convenience functions, includes the [Quicklisp](https://www.quicklisp.org/beta/) installer

## Tmux

`C-s` leader key

## X11

`.Xmodmap` file for keybindings

## Zsh

Emacs keybindings, custom prompt, history, and tab completion
