;;; ... -*- lexical-binding: t -*-

;;-------------------;;
;; Setup use-package ;;
;;-------------------;;

(require 'package)

(add-to-list 'package-archives '("melpa" . "https://melpa.org/packages/") t)

(package-initialize)

(unless package-archive-contents
  (package-refresh-contents))

(unless (package-installed-p 'use-package)
  (package-install 'use-package))

(require 'use-package)

(setq use-package-always-ensure nil)

;; don't append custom parameters to this file
(setq custom-file (expand-file-name "custom.el" user-emacs-directory))
(load custom-file :noerror)

;;--------------;;
;; Early Extras ;;
;;--------------;;

(let* ((extras-dir (concat user-emacs-directory "early-extras"))
       (extras-files (ignore-errors (directory-files extras-dir t "^.*\\.el$"))))
  (dolist (file extras-files) (load file)))

;;----------;;
;; Packages ;;
;;----------;;

(use-package exec-path-from-shell
  :ensure t
  :config
  (when (memq window-system '(mac ns x))
    (exec-path-from-shell-initialize)))

(use-package smartparens
  :ensure t
  :hook ((emacs-lisp-mode . smartparens-strict-mode)
         (lisp-mode . smartparens-strict-mode)
         (lisp-interaction-mode . smartparens-strict-mode)
         (ielm-mode . smartparens-strict-mode)
         (sly-mode . smartparens-strict-mode)
         (scheme-mode . smartparens-strict-mode))
  :config
  (smartparens-global-mode)
  (require 'smartparens-config)

  (define-key smartparens-strict-mode-map (kbd "C-<backspace>") 'sp-backspace)
  (define-key smartparens-strict-mode-map (kbd "C-<return>") 'sp-return)

  (evil-define-minor-mode-key 'normal 'smartparens-mode
    (kbd "C-.") 'sp-smart-slurp)
  (evil-define-minor-mode-key 'normal 'smartparens-mode
    (kbd "C-,") 'sp-forward-barf-sexp)
  (evil-define-minor-mode-key 'normal 'smartparens-mode
    (kbd ">") 'sp-smart-slurp)
  (evil-define-minor-mode-key 'normal 'smartparens-mode
    (kbd "<") 'sp-forward-barf-sexp) )

(use-package hungry-delete
  :ensure t
  :hook ((smartparens-strict-mode . hungry-delete-mode)
         (rustic-mode . hungry-delete-mode))
  :config (setq hungry-delete-join-reluctantly t))

(setq evil-want-integration t evil-want-keybinding nil)

(use-package evil
  :ensure t
  :demand t
  :config
  (evil-mode 1)
  (evil-set-undo-system 'undo-redo)
  (define-key evil-window-map "w" 'other-frame)
  (define-key evil-window-map "b" 'xref-go-back)
  (define-key evil-motion-state-map "C-w b" nil)
  (evil-define-key 'insert eshell-mode-map (kbd "RET") #'eshell-send-input)
  (evil-define-key 'insert inferior-emacs-lisp-mode-map (kbd "RET") #'ielm-return))

(use-package evil-collection
  :ensure t
  :demand t
  :config (evil-collection-init))

(use-package evil-smartparens
  :ensure t
  :hook (smartparens-enabled . evil-smartparens-mode))

(use-package corfu
  :ensure t
  :custom (corfu-auto t)
  :config
  (global-corfu-mode)
  (setq tab-always-indent 'complete))

(use-package savehist
  :config (savehist-mode))

(use-package vertico
  :ensure t
  :config (vertico-mode))

(use-package orderless
  :ensure t
  :custom
  (completion-styles '(orderless flex basic))
  (completion-category-overrides '((file (styles basic partial-completion)))))

(use-package marginalia
  :ensure t
  :config (marginalia-mode))

(use-package consult
  :ensure t
  :bind (("C-x C-b" . consult-buffer)
         ("C-x C-g" . consult-ripgrep)
         ("C-x C-h" . consult-ripgrep-here)
         ("C-x C-d" . consult-ripgrep-where)
         ("C-x C-v" . consult-vterm)))

(use-package swiper
  :ensure t
  :config (evil-define-key nil evil-normal-state-map (kbd "/") 'swiper))

(use-package symbol-overlay
  :ensure t
  :hook ((emacs-lisp-mode . symbol-overlay-mode)
         (lisp-mode . symbol-overlay-mode)
         (lisp-interaction-mode . symbol-overlay-mode)
         (ielm-mode . symbol-overlay-mode)
         (sly-mode . symbol-overlay-mode)))

(use-package doom-modeline
  :ensure t
  :config
  (setq doom-modeline-icon (display-graphic-p))
  (setq doom-modeline-percent-position nil)
  (setq doom-modeline-position-column-line-format '("%l:%c"))
  (doom-modeline-mode 1)
  (line-number-mode)
  (column-number-mode))

(use-package modus-themes
  :ensure t
  :demand t)

(use-package doric-themes
  :ensure t
  :demand t)

(use-package ef-themes
  :ensure t
  :demand t)

(if (display-graphic-p)
    (use-package auto-dark
      :ensure t
      :hook
      ((auto-dark-dark-mode  . (lambda () (apply-theme 'dark)))
       (auto-dark-light-mode . (lambda () (apply-theme 'light))))
      :custom
      (custom-safe-themes t)
      (auto-dark-allow-osascript t)
      :init
      (auto-dark-mode 1))
  ;; xterm alternative
  (progn
    (setq xterm-extra-capabilities '(modifyOtherKeys setSelection getSelection reportBackground))
    (defvar tty-theme-timer nil)
    (defun update-theme ()
      (apply-theme (if (eq 'dark (terminal-parameter nil 'background-mode))
                       'dark
                     'light)))
    (defun setup-tty-theme ()
      (when (fboundp 'xterm--report-background-handler)
        (let ((evil-inhibit-esc t))
          (define-key input-decode-map "\e]11;"
            (lambda (&optional _prompt)
              (set-terminal-parameter nil 'tty-theme-pending nil)
              (let ((xterm-query-timeout 0.2))
                (xterm--report-background-handler))
              (when-let* ((rgb (terminal-parameter nil 'xterm--background-color)))
                (apply #'xterm--set-background-mode rgb))
              (update-theme)
              [])))
        (set-terminal-parameter nil 'tty-theme-handler t))
      (update-theme))
    (defun refresh-tty-theme ()
      (let ((pending (terminal-parameter nil 'tty-theme-pending)))
        (when (and (tty-type)
                   (current-idle-time)
                   (not (input-pending-p))
                   (null this-command)
                   (zerop (recursion-depth))
                   (not (active-minibuffer-window))
                   (terminal-parameter nil 'tty-theme-handler)
                   (or (null pending) (> (float-time (time-since pending)) 5.0)))
          (set-terminal-parameter nil 'tty-theme-pending (current-time))
          (send-string-to-terminal "\e]11;?\e\\"))))
    (with-eval-after-load 'term
      ;; term-raw-map skips ESC O and ESC [ for terminal escape sequences,
      ;; but binds ESC ] to term-send-raw-meta, which intercepts OSC 11 replies.
      (define-key term-raw-map "\e]" nil))
    (add-hook 'tty-setup-hook #'setup-tty-theme)
    (when (tty-type)
      (setup-tty-theme))
    (when (timerp tty-theme-timer)
      (cancel-timer tty-theme-timer))
    (setq tty-theme-timer (run-with-timer 1 1 #'refresh-tty-theme))))

(when (display-graphic-p)
  (use-package vterm
    :ensure t
    :init
    (setq consult-source-vterm-buffer
          `( :name "VTerm Buffer"
             :hidden nil
             :category buffer
             :face consult-buffer
             :history buffer-name-history
             :state ,#'consult--buffer-state
             :items
             ,(lambda ()
                (consult--buffer-query
                 :sort 'visibility
                 :as #'consult--buffer-pair
                 :predicate
                 (lambda (buf)
                   (eq 'vterm-mode (buffer-local-value 'major-mode buf)))))))))

(use-package sly
  :ensure t
  :config
  (define-key sly-mode-map (kbd "C-w d") 'sly-edit-definition)
  (define-key sly-mode-map (kbd "C-w b") 'sly-pop-find-definition-stack)
  (define-key sly-mode-map (kbd "C-s t") 'sly-toggle-trace-fdefinition)
  (put 'do 'common-lisp-indent-function 0)
  (put 'do 'sly-common-lisp-indent-function 0)
  (setq sly-lisp-implementations
        '((sbcl ("sbcl") :coding-system utf-8-unix)
          (qlot ("qlot" "exec" "sbcl") :coding-system utf-8-unix))))

(use-package clhs
  :ensure t)

(use-package rustic
  :ensure t
  :custom
  (rustic-analyzer-command
   (if (file-exists-p "~/.cargo/bin/rust-analyzer")
       '("~/.cargo/bin/rust-analyzer")
     '("rust-analyzer")))
  :config
  (setq rustic-lsp-client 'eglot))

(use-package python-mode
  :custom
  (python-shell-dedicated 'buffer)
  (python-shell-interpreter "uv")
  (python-shell-interpreter-args "run python -i")
  (python-check-command "uv run ruff check")
  :bind (("C-c C-c" . python-shell-send-defun)
         ("C-c C-k" . python-shell-send-buffer)))

(use-package web-mode
  :ensure t
  :hook ((html-mode . web-mode))
  :config (setq web-mode-markup-indent-offset 2))

(use-package gnuplot
  :ensure t)

(cl-flet ((disable-in-tramp ()
            (when (file-remote-p default-directory)
              (git-gutter-mode 0))))
  (if (display-graphic-p)
      (use-package git-gutter-fringe
        :ensure t
        :config
        (git-gutter:start-update-timer)
        (global-git-gutter-mode 1)
        (add-hook 'find-file-hook #'disable-in-tramp)
        (add-hook 'dired-mode-hook #'disable-in-tramp) )
    (use-package git-gutter
      :ensure t
      :config
      (git-gutter:start-update-timer)
      (global-git-gutter-mode 1)
      (add-hook 'find-file-hook #'disable-in-tramp)
      (add-hook 'dired-mode-hook #'disable-in-tramp))))

(when (not (display-graphic-p))
  (use-package clipetty
    :ensure t
    :hook (after-init . global-clipetty-mode))

  (use-package kkp
    :ensure t
    :config
    (global-kkp-mode +1)))

(use-package magit
  :ensure t)

;;-----;;
;; Org ;;
;;-----;;

(use-package org
  :config
  (push 'org-tempo org-modules)
  (org-babel-do-load-languages
   'org-babel-load-languages
   '((lisp . t) (sqlite . t) (gnuplot . t) (python . t)))
  (setq org-babel-lisp-eval-fn 'sly-eval)
  (setq org-image-actual-width 420)
  (setq org-startup-with-inline-images t)
  (setq org-confirm-babel-evaluate nil)
  (add-hook 'org-babel-after-execute-hook
            #'(lambda ()
                (org-display-inline-images)
                (org-redisplay-inline-images))))

(use-package org-sliced-images
  :ensure t
  :config (org-sliced-images-mode))

;;------------;;
;; Formatting ;;
;;------------;;

(defvar *auto-format* nil)

(setq-default indent-tabs-mode nil)
(setq js-indent-level 2)

(add-hook 'before-save-hook #'(lambda () (when *auto-format* (format-buffer))))
(add-hook 'after-save-hook #'(lambda () (when *auto-format* (format-buffer-in-place t))))

;;------------;;
;; Appearance ;;
;;------------;;

;; get lambda symbol and stuff
(global-prettify-symbols-mode)

;; slim down GUI
(menu-bar-mode -1)
(tool-bar-mode -1)
(ignore-errors (scroll-bar-mode -1))
(global-display-line-numbers-mode 0)

;; big and pretty font
(set-face-attribute 'default nil :height 140)
(ignore-errors (set-face-attribute 'default nil :font "SF Mono-16"))

;;--------;;
;; Themes ;;
;;--------;;

(defconst available-dark-themes
  (append (seq-filter (lambda (th) (string-prefix-p "modus-vivendi" (symbol-name th))) modus-themes-items)
          doric-themes-dark-themes
          ef-themes-dark-themes)
  "Allowed dark themes (Modus, Doric, and Ef).")

(defconst available-light-themes
  (append (seq-filter (lambda (th) (string-prefix-p "modus-operandi" (symbol-name th))) modus-themes-items)
          doric-themes-light-themes
          ef-themes-light-themes)
  "Allowed light themes (Modus, Doric, and Ef).")

(defvar current-theme-appearance nil)
(defvar theme-previewing nil)

(defun select-theme (theme)
  (unless (memq theme custom-enabled-themes)
    (mapc #'disable-theme custom-enabled-themes)
    (cond
     ((memq theme doric-themes-collection) (doric-themes-load-theme theme))
     (t (modus-themes-load-theme theme)))))

(defun theme-option-set (sym val)
  (let ((changed (not (and (boundp sym) (eq (default-value sym) val))))
        (appearance (if (eq sym 'dark-theme) 'dark 'light)))
    (set-default sym val)
    (when (and changed (not theme-previewing) (eq current-theme-appearance appearance))
      (run-at-time 0 nil #'apply-theme appearance))))

(defcustom dark-theme 'modus-vivendi
  "Dark theme to use (Modus, Doric, or Ef)."
  :type `(choice ,@(mapcar (lambda (th) `(const ,th)) available-dark-themes))
  :group 'faces
  :set #'theme-option-set)

(defcustom light-theme 'modus-operandi-tinted
  "Light theme to use (Modus, Doric, or Ef)."
  :type `(choice ,@(mapcar (lambda (th) `(const ,th)) available-light-themes))
  :group 'faces
  :set #'theme-option-set)

(defun apply-theme (appearance)
  (setq current-theme-appearance appearance)
  (unless theme-previewing
    (select-theme (if (eq appearance 'dark) dark-theme light-theme))))

(defun read-theme (prompt themes default)
  (require 'consult)
  (let ((theme-previewing t)
        (saved-theme (car custom-enabled-themes))
        (candidates (mapcar #'symbol-name themes)))
    (consult--read
     candidates
     :prompt prompt
     :require-match t
     :category 'theme
     :sort nil
     :default (symbol-name default)
     :lookup (lambda (selected &rest _)
               (when (member selected candidates)
                 (intern-soft selected)))
     :state (lambda (action theme)
              (with-selected-window (or (active-minibuffer-window)
                                        (selected-window))
                (pcase action
                  ('preview (when theme (select-theme theme)))
                  ('return (when (and (null theme) saved-theme)
                             (select-theme saved-theme)))))))))

(defun current-appearance ()
  (or current-theme-appearance (frame-parameter nil 'background-mode)))

(defun set-theme (theme)
  "Select a THEME for the current appearance and save it to `custom-file'."
  (interactive
   (list (if (eq (current-appearance) 'dark)
             (read-theme "Dark theme: " available-dark-themes dark-theme)
           (read-theme "Light theme: " available-light-themes light-theme))))
  (customize-save-variable (if (eq (current-appearance) 'dark) 'dark-theme 'light-theme) theme)
  (select-theme theme))

(defun random-theme ()
  "Pick a random theme for the current appearance and save it to `custom-file'."
  (interactive)
  (let* ((darkp (eq (current-appearance) 'dark))
         (current (if darkp dark-theme light-theme))
         (pool (remq current (if darkp available-dark-themes available-light-themes)))
         (theme (nth (random (length pool)) pool)))
    (set-theme theme)
    (message "Theme set to %s" theme)))

(defun uninteractive (sym)
  (when (commandp sym)
    (let ((fn (symbol-function sym)))
      (if (autoloadp fn)
          (progn
            (fset sym (list 'autoload (nth 1 fn) (nth 2 fn) nil (nth 4 fn)))
            (eval-after-load (nth 1 fn) `(uninteractive ',sym)))
        (fset sym (lambda (&rest args) (apply fn args)))))))

(dolist (cmd '(load-theme disable-theme enable-theme customize-themes consult-theme toggle-theme theme-choose-variant modus-themes-select modus-themes-select-dark modus-themes-select-light modus-themes-toggle modus-themes-rotate modus-themes-rotate-dark modus-themes-rotate-light modus-themes-load-random modus-themes-load-random-dark modus-themes-load-random-light doric-themes-select doric-themes-toggle doric-themes-rotate doric-themes-rotate-dark doric-themes-rotate-light doric-themes-load-random doric-themes-load-random-dark doric-themes-load-random-light ef-themes-select ef-themes-select-dark ef-themes-select-light ef-themes-toggle ef-themes-rotate ef-themes-load-random ef-themes-load-random-dark ef-themes-load-random-light))
  (uninteractive cmd))

;;------;;
;; Misc ;;
;;------;;

;; get rid of plugin warnings
(setq warning-minimum-level :emergency)

;; fancy scrolling
(setq scroll-conservatively 101)
(setq scroll-margin 2)

;; mouse and trackpad scrolling in terminal
(unless (display-graphic-p) (xterm-mouse-mode 1))

;; overflowing long lines
(setq-default truncate-lines t)

;; too many direds
(setq dired-kill-when-opening-new-dired-buffer t)

(global-auto-revert-mode t)

;;----------;;
;; Commands ;;
;;----------;;

(defun quit-dwim ()
  "Quit the minibuffer from anywhere, close `*Completions*', else `keyboard-quit.'"
  (interactive)
  (cond
   ((region-active-p) (keyboard-quit))
   ((derived-mode-p 'completion-list-mode) (delete-completion-window))
   ((> (minibuffer-depth) 0) (abort-recursive-edit))
   (t (keyboard-quit))))

(defun vterm-new ()
  "Create a new `vterm' buffer."
  (interactive)
  (vterm t))

(defun vterm-rename (arg)
  "Rename current `vterm' buffer."
  (interactive "MRename terminal: ")
  (rename-buffer (format "*vterm-%s*" arg) t))

(defun vterm-kill-ssh ()
  "Force kill SSH connection."
  (interactive)
  (vterm-send-return)
  (vterm-send-key "~")
  (vterm-send-key "."))

(defun consult-vterm ()
  "Consult all `vterm' buffers."
  (interactive)
  (consult-buffer '(consult-source-vterm-buffer)))

(defun consult-ripgrep-here ()
  "Run `consult-ripgrep' from the current directory."
  (interactive)
  (consult-ripgrep
   (directory-file-name default-directory)))

(defun consult-ripgrep-where ()
  "Run `consult-ripgrep' from the specified directory."
  (interactive)
  (consult-ripgrep
   (read-directory-name "Where: ")))

(defun close-saved-buffers ()
  "Utility to clean up all the buffers I accumulate."
  (interactive)
  (cl-flet ((savedp (buf)
              (when-let* ((name (buffer-file-name buf)))
                (and (file-exists-p name)
                     (not (buffer-modified-p buf))))))
    (cl-mapcar #'kill-buffer (cl-remove-if-not #'savedp (buffer-list)))))

(defun untabify-buffer ()
  "Untabify the whole buffer."
  (save-excursion (untabify (point-min) (point-max))))

(defun toggle-auto-format ()
  "Toggles *auto-format*, this effects formatting on save and in smartparens."
  (interactive)
  (message "auto-format set to %S." (setq *auto-format* (not *auto-format*))))

(defun config ()
  "Open init.el"
  (interactive)
  (find-file (expand-file-name "init.el" user-emacs-directory)))

(defun indent-buffer ()
  "Indent and untabify the whole buffer."
  (interactive)
  (unless (eq major-mode 'yaml-mode)
    (save-excursion
      (indent-region (point-min) (point-max)))))

(defun format-buffer ()
  "Remove trailing space, indent, and untabify buffer."
  (interactive)
  (cond
   ((member major-mode '(lisp-mode emacs-lisp-mode c-mode sly-mrepl-mode))
    (indent-buffer)
    (untabify-buffer)
    (delete-trailing-whitespace))

   (t nil)))

(defun format-buffer-in-place (&optional no-save-p)
  "Format files in-place"
  (interactive)
  (when no-save-p (save-buffer))
  (cond
   ((member major-mode '(python-mode python-ts-mode))
    (shell-command
     (format "uv run ruff format %s"
             (buffer-file-name (current-buffer)))))

   (t nil))
  (revert-buffer nil t))

(defun increase-font-size ()
  "Increase font size by 10 units."
  (interactive)
  (let ((h (+ (face-attribute 'default :height) 10)))
    (set-face-attribute 'default nil :height h)))

(defun decrease-font-size ()
  "Decrease font size by 10 units."
  (interactive)
  (let ((h (- (face-attribute 'default :height) 10)))
    (set-face-attribute 'default nil :height h)))

;;--------------;;
;; Lisp Editing ;;
;;--------------;;

(defun sp-wants-space-after-p ()
  (not (or (looking-at "\\s-")
           (looking-at ")")
           (looking-at "]")
           (looking-at "}"))))

(defun sp-wants-space-before-p ()
  (not (or (char-equal ?\( (char-before (point)))
           (char-equal ?\{ (char-before (point)))
           (char-equal ?\) (char-after (point)))
           (char-equal ?\} (char-after (point))))))

(defun sp-smart-slurp ()
  "Forward slurp and try to insert space."
  (interactive)
  (sp-forward-slurp-sexp)
  (skip-syntax-forward "w_")
  (when (sp-wants-space-after-p)
    (insert " ")))

(defun sp-return ()
  "Insert newline and format if *auto-format*."
  (interactive)
  (newline)
  (when (eq major-mode 'sly-mrepl-mode)
    (sly-mrepl-indent-and-complete-symbol nil))
  (when *auto-format* (format-buffer))
  (skip-chars-forward " \t"))

(defun sp-backspace ()
  "Delete preceding whitespace and format if *auto-format*."
  (interactive)
  (delete-trailing-whitespace)
  (if (looking-back "^[ \t]+" (line-beginning-position))
      (progn (delete-horizontal-space)
             (delete-backward-char 1)
             (when (sp-wants-space-before-p) (insert " ")))
    (delete-backward-char 1))
  (when *auto-format* (format-buffer)))

;;-------------;;
;; Keybindings ;;
;;-------------;;

(keymap-global-set "C-g" #'quit-dwim)
(keymap-global-set "<escape>" #'quit-dwim)

(with-eval-after-load 'transient
  (keymap-set transient-map "<escape>" #'transient-quit-one))

(define-key emacs-lisp-mode-map (kbd "C-c C-c") 'eval-last-sexp)
(define-key emacs-lisp-mode-map (kbd "C-c C-k") 'eval-buffer)

(cl-defmacro define-keys (keymap &body bindings)
  `(progn ,@(mapcar
             (lambda (binding)
               `(define-key ,keymap
                            ,(car binding)
                            ,(cadr binding)))
             bindings)))

(defvar custom-emulation-keymap
  (let ((map (make-sparse-keymap)))
    (define-keys
     map
     ((kbd "C-=") 'increase-font-size)
     ((kbd "C--") 'decrease-font-size)
     ((kbd "C-h") 'windmove-left)
     ((kbd "C-j") 'windmove-down)
     ((kbd "C-k") 'windmove-up)
     ((kbd "C-l") 'windmove-right)
     ((kbd "C-w b") 'xref-go-back)
     ((kbd "C-c C-q") 'indent-buffer)
     ((kbd "M-l q") 'sly-quit-lisp)
     ((kbd "M-l s") 'sly)
     ((kbd "M-l p") 'run-python)
     ((kbd "M-l v") 'vterm)
     ((kbd "M-l n") 'vterm-new)
     ((kbd "M-l t") 'ansi-term)
     ((kbd "M-l e") 'eshell)
     ((kbd "M-l m") 'ielm))
    map))

(defvar custom-keymap
  (let ((map (make-sparse-keymap)))
    (define-keys
     map
     ((kbd "C-w d") 'evil-goto-definition))
    map))

(define-minor-mode custom-emulation-mode
  "Custom emulation keybindings."
  :global t :keymap custom-emulation-keymap)

(add-to-list 'emulation-mode-map-alists
             `((custom-emulation-mode . ,custom-emulation-keymap)))

(define-minor-mode custom-mode
  "Custom keybindings."
  :global t :keymap custom-keymap)

(custom-emulation-mode)
(custom-mode)

;;--------;;
;; Extras ;;
;;--------;;

(let* ((extras-dir (concat user-emacs-directory "extras"))
       (extras-files (ignore-errors (directory-files extras-dir t "^.*\\.el$"))))
  (dolist (file extras-files) (load file)))
