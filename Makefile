UNAME := $(shell uname)
PACKAGES := emacs fonts ghostty nvim provision sbcl tmux x11 zsh

stow:
	stow $(PACKAGES) -v
	stow --no-folding claude -v
	mkdir -p $(HOME)/.agents/skills $(HOME)/.claude/skills
	stow -d agents/.agents -t $(HOME)/.agents/skills skills -v
	stow -d agents/.agents -t $(HOME)/.claude/skills skills -v

unstow:
	stow -D $(PACKAGES) -v
	stow --no-folding -D claude -v
	stow -D -d agents/.agents -t $(HOME)/.agents/skills skills -v
	stow -D -d agents/.agents -t $(HOME)/.claude/skills skills -v

clean:
	find . -type f -name '*.fasl' -delete
	find . -type f -name '*~' -delete

tree:
	tree --gitignore -a -I .git
