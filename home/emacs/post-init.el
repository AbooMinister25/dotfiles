;; post-init.el --- DESCRIPTION -*- no-byte-compile: t; lexical-binding: t; -*-

;; Misc. emacs configuration
(use-package emacs
  :init
  (pixel-scroll-precision-mode t)
  (set-face-attribute 'default nil
                      :font (font-spec 
			                 :family "FiraCode Nerd Font" 
			                 :size 10.0))
  (set-face-attribute 'fixed-pitch nil
                      :font (font-spec
                             :family "FiraCode Nerd Font"
                             :size 10.0))
  (set-face-attribute 'variable-pitch nil
                      :font (font-spec
                             :family "FiraCode Nerd Font"
                             :size 10.0))

  :hook ((prog-mode . display-line-numbers-mode)
         (text-mode . display-line-numbers-mode)
         (conf-mode . display-line-numbers-mode))

  :custom
  (undo-limit 67108864)
  (undo-strong-limit 100663296)
  (undo-outer-limit 1006632960))

;; Native compilation enhances Emacs performance by converting Elisp code into
;; native machine code, resulting in faster execution and improved
;; responsiveness.
;;
;; Ensure adding the following compile-angel code at the very beginning
;; of your `~/.emacs.d/post-init.el` file, before all other packages.
(use-package compile-angel
  :demand t
  :config
  ;; The following disables compilation of packages during installation;
  ;; compile-angel will handle it.
  (setq package-native-compile nil)

  ;; Set `compile-angel-verbose' to nil to disable compile-angel messages.
  ;; (When set to nil, compile-angel won't show which file is being compiled.)
  (setq compile-angel-verbose t)

  ;; The following directive prevents compile-angel from compiling your init
  ;; files. If you choose to remove this push to `compile-angel-excluded-files'
  ;; and compile your pre/post-init files, ensure you understand the
  ;; implications and thoroughly test your code. For example, if you're using
  ;; the `use-package' macro, you'll need to explicitly add:
  ;; (eval-when-compile (require 'use-package))
  ;; at the top of your init file.
  (push "/init.el" compile-angel-excluded-files)
  (push "/early-init.el" compile-angel-excluded-files)
  (push "/pre-init.el" compile-angel-excluded-files)
  (push "/post-init.el" compile-angel-excluded-files)
  (push "/pre-early-init.el" compile-angel-excluded-files)
  (push "/post-early-init.el" compile-angel-excluded-files)

  ;; A local mode that compiles .el files whenever the user saves them.
  ;; (add-hook 'emacs-lisp-mode-hook #'compile-angel-on-save-local-mode)

  ;; A global mode that compiles .el files prior to loading them via `load' or
  ;; `require'. Additionally, it compiles all packages that were loaded before
  ;; the mode `compile-angel-on-load-mode' was activated.
  (compile-angel-on-load-mode 1))

(use-package exec-path-from-shell
  :if (and (or (display-graphic-p) (daemonp))
           (eq system-type 'darwin)) ; macOS only
  :demand t
  :functions exec-path-from-shell-initialize
  :config
  (dolist (var '("TMPDIR"
                 "SSH_AUTH_SOCK" "SSH_AGENT_PID"
                 "GPG_AGENT_INFO"
                 ;; "FZF_DEFAULT_COMMAND" "FZF_DEFAULT_OPTS" ; fzf
                 ;; "VIRTUAL_ENV" ; Python
                 ;; "GOPATH" "GOROOT" "GOBIN" ; Go
                 ;; "CARGO_HOME" "RUSTUP_HOME" ; Rust
                 ;; "NVM_DIR" "NODE_PATH" ; Node/JS
                 "LANG" "LC_CTYPE"))
    (add-to-list 'exec-path-from-shell-variables var))
  ;; Initialize
  (exec-path-from-shell-initialize))

;; Load each buffer's direnv environment before language-server hooks run.
;; Only .envrc files explicitly approved with `direnv allow' are loaded.
(use-package envrc
  :demand t
  :config
  (envrc-global-mode 1))

;; Auto-revert in Emacs is a feature that automatically updates the
;; contents of a buffer to reflect changes made to the underlying file
;; on disk.
(use-package autorevert
  :ensure nil
  :commands (auto-revert-mode global-auto-revert-mode)
  :hook
  (after-init . global-auto-revert-mode)
  :init
  ;; (setq auto-revert-verbose t)
  (setq auto-revert-interval 3)
  (setq auto-revert-remote-files nil)
  (setq auto-revert-use-notify t)
  (setq auto-revert-avoid-polling nil))

;; Recentf is an Emacs package that maintains a list of recently
;; accessed files, making it easier to reopen files you have worked on
;; recently.
(use-package recentf
  :ensure nil
  :commands (recentf-mode recentf-cleanup)
  :hook
  (after-init . recentf-mode)

  :init
  (setq recentf-auto-cleanup (if (daemonp) 300 'never))
  (setq recentf-exclude
        (list "\\.tar$" "\\.tbz2$" "\\.tbz$" "\\.tgz$" "\\.bz2$"
              "\\.bz$" "\\.gz$" "\\.gzip$" "\\.xz$" "\\.zip$"
              "\\.7z$" "\\.rar$"
              "COMMIT_EDITMSG\\'"
              "\\.\\(?:gz\\|gif\\|svg\\|png\\|jpe?g\\|bmp\\|xpm\\)$"
              "-autoloads\\.el$" "autoload\\.el$"))

  :config
  ;; A cleanup depth of -90 ensures that `recentf-cleanup' runs before
  ;; `recentf-save-list', allowing stale entries to be removed before the list
  ;; is saved by `recentf-save-list', which is automatically added to
  ;; `kill-emacs-hook' by `recentf-mode'.
  (add-hook 'kill-emacs-hook #'recentf-cleanup -90))

;; savehist is an Emacs feature that preserves the minibuffer history between
;; sessions. It saves the history of inputs in the minibuffer, such as commands,
;; search strings, and other prompts, to a file. This allows users to retain
;; their minibuffer history across Emacs restarts.
(use-package savehist
  :ensure nil
  :commands (savehist-mode savehist-save)
  :hook
  (after-init . savehist-mode)
  :init
  (setq history-length 300)
  (setq savehist-autosave-interval 600))

;; save-place-mode enables Emacs to remember the last location within a file
;; upon reopening. This feature is particularly beneficial for resuming work at
;; the precise point where you previously left off.
(use-package saveplace
  :ensure nil
  :commands (save-place-mode save-place-local-mode)
  :hook
  (after-init . save-place-mode)
  :init
  (setq save-place-limit 400))

;; minibuffer (completion, commands, etc)
(use-package vertico
  :config
  (vertico-mode))

(use-package orderless
  :custom
  (completion-styles '(orderless basic))
  (completion-category-overrides '((file (styles partial-completion)))))

(use-package marginalia
  :commands (marginalia-mode marginalia-cycle)
  :hook (after-init . marginalia-mode))

(use-package embark
  :bind
  (("C-." . embark-act)
   ("C-;" . embark-dwim)
   ("C-h B" . embark-bindings))

  :init
  (setq prefix-help-command #'embark-prefix-help-command)

  :config
  (add-to-list 'display-buffer-alist
               '("\\`\\*Embark Collect \\(Live\\|Completions\\)\\*"
                 nil
                 (window-parameters (mode-line-format . none)))))

(use-package embark-consult
  :hook
  (embark-collect-mode . consult-preview-at-point-mode))

(use-package consult
  :bind (([remap Info-search] . consult-info) ;; search Emacs info manuals.
         ;; C-c commands
         ("C-c h" . consult-history) ;; browse input history in any context.
         ;; C-x commands
         ("C-x b" . consult-buffer) ;; buffer switcher
         ("C-x 4 b" . consult-buffer-other-window) ;; buffer switcher, open in another window.
         ("C-x 5 b" . consult-buffer-other-frame) ;; buffer switcher, open in another frame.
         ("C-x t b" . consult-buffer-other-tab) ;; buffer switcher, open in another tab.
         ("C-x p b" . consult-project-buffer) ;; buffer switcher, limited to current project.
         ;; M-g commands
         ("M-g e" . consult-compile-error) ;; jump to compilation error.
         ("M-g f" . consult-flymake) ;; jump to flymake diagnostic.
         ("M-g i" . consult-imenu) ;; jump to function/class/heading.
         ;; M-s commands
         ("M-s l" . consult-line) ;; search lines in current buffer.
         ("M-s g" . consult-ripgrep) ;; search with ripgrep.
         ("M-s e" . consult-isearch-history) ;; browse previous isearch search terms.
         :map isearch-mode-map
         ("M-e" . consult-isearch-history)
         ("M-s e" . consult-isearch-history)
         ("M-s l" . consult-line)
         :map minibuffer-local-map
         ("M-s" . consult-history)
         ("M-r" . consult-history))

  :hook (completion-list-mode . consult-preview-at-point-mode)

  :init
  (setq register-preview-delay 0.5
        register-preview-function #'consult-register-format)
  (advice-add #'register-preview :override #'consult-register-window))

;; Built-in project management. Git repositories are detected automatically;
;; an empty .project file also marks a directory as a project root.
(use-package project
  :straight nil
  :ensure nil
  :preface
  (defun my/project-open ()
    "Open a project with a blank editor and Treemacs."
    (interactive)
    (let* ((root (project-root (project-current t)))
           (buffer (get-buffer-create "*project-start*")))
      (with-current-buffer buffer
        (setq-local default-directory root))
      (switch-to-buffer buffer)
      (require 'treemacs)
      (treemacs-add-and-display-current-project)
      (select-window (get-buffer-window buffer))))
  :commands (project-switch-project project-find-file project-compile
             project-dired project-remember-projects-under
             project-forget-project)
  :custom
  (project-vc-extra-root-markers '(".project"))
  ;; Keep project history with the other runtime files under var/.
  (project-list-file (expand-file-name "projects" user-emacs-directory))
  (project-switch-commands 'my/project-open))

;; in-buffer completion

(use-package corfu
  :commands (corfu-mode global-corfu-mode)

  :hook ((prog-mode . corfu-mode)
         (shell-mode . corfu-mode)
         (eshell-mode . corfu-mode)
         (agent-shell-mode . my/agent-shell-corfu)
         (agent-shell-viewport-edit-mode . my/agent-shell-corfu))

  :bind (:map corfu-map
              ("RET" . nil))

  :custom
  (corfu-auto t)
  (read-extended-command-predicate #'command-completion-default-include-p)
  (text-mode-ispell-word-completion nil)
  (tab-always-indent 'complete)

  :init
  (defun my/agent-shell-corfu ()
    "Show completion at point while letting Agent Shell trigger / and @."
    (setq-local corfu-auto nil)
    (corfu-mode 1))

  :config
  (setq corfu-auto-delay 0
        corfu-auto-prefix 0
        corfu-auto-trigger "."
        corfu-quit-no-match 'separator)
  (corfu-popupinfo-mode 1))

(use-package nerd-icons-corfu
  :after corfu
  :config
  (add-to-list 'corfu-margin-formatters #'nerd-icons-corfu-formatter))

(use-package cape
  :commands (cape-dabbrev cape-file cape-elisp-block)
  :bind ("C-c p" . cape-prefix-map)

  :init
  (add-hook 'completion-at-point-functions #'cape-dabbrev)
  (add-hook 'completion-at-point-functions #'cape-file)
  (add-hook 'completion-at-point-functions #'cape-elisp-block))

;; undo-fu
(use-package undo-fu
  :commands (undo-fu-only-undo
             undo-fu-only-redo
             undo-fu-only-redo-all
             undo-fu-disable-checkpoint)

  :config
  (global-unset-key (kbd "C-z"))
  (global-set-key (kbd "C-z") 'undo-fu-only-undo)
  (global-set-key (kbd "C-S-z") 'undo-fu-only-redo))

(use-package undo-fu-session
  :commands undo-fu-session-global-mode
  :hook (after-init . undo-fu-session-global-mode))

;; evil-mode
(use-package evil
  :commands (evil-mode evil-define-key)
  :hook (after-init . evil-mode)

  :init
  (setq evil-want-integration t
        evil-want-fine-undo t
        evil-want-C-u-scroll t
        evil-want-keybinding nil)

  :custom
  (evil-undo-system 'undo-fu)
  (evil-split-window-below t)
  (evil-vsplit-window-right t))

(use-package evil-collection
  :after evil

  :init
  (setq evil-collection-setup-minibuffer t)

  :config
  (evil-collection-init))

(use-package evil-commentary
  :after evil
  :config
  (evil-commentary-mode))

(use-package evil-surround
  :after evil
  :hook (after-init . global-evil-surround-mode))

;; Doom-style leader keys (SPC in Evil's normal, visual, and motion states).
(use-package general
  :after evil
  :demand t
  :config
  (general-create-definer my/leader
    :states '(normal visual motion)
    :keymaps 'override
    :prefix "SPC")

  (my/leader
    "SPC" '(execute-extended-command :which-key "M-x")
    "."   '(find-file :which-key "find file")
    ","   '(consult-buffer :which-key "switch buffer")

    "a"   '(:ignore t :which-key "agents")
    "aa"  '(agent-shell :which-key "open agent")
    "an"  '(agent-shell-new-shell :which-key "new agent session")
    "at"  '(agent-shell-toggle :which-key "toggle agent window")
    "al"  '(agent-shell-list-buffers :which-key "list open sessions")
    "ac"  '(agent-shell-prompt-compose :which-key "compose prompt")
    "as"  '(agent-shell-send-dwim :which-key "add context to prompt")

    "f"   '(:ignore t :which-key "files")
    "ff"  '(find-file :which-key "find file")
    "fs"  '(save-buffer :which-key "save file")
    "fr"  '(consult-recent-file :which-key "recent files")

    "b"   '(:ignore t :which-key "buffers")
    "bb"  '(consult-buffer :which-key "switch buffer")
    "bd"  '(kill-current-buffer :which-key "kill buffer")
    "bn"  '(next-buffer :which-key "next buffer")
    "bp"  '(previous-buffer :which-key "previous buffer")

    "p"   '(:ignore t :which-key "projects")
    "pp"  '(project-switch-project :which-key "switch project")
    "pf"  '(project-find-file :which-key "find project file")
    "pb"  '(consult-project-buffer :which-key "project buffers")
    "pc"  '(project-compile :which-key "compile")
    "ps"  '(consult-ripgrep :which-key "search project")
    "pd"  '(project-dired :which-key "project directory")
    "pe"  '(ghostel-project :which-key "project terminal")
    "pE"  '(ghostel-project-list-buffers :which-key "pick project terminal")
    "po"  '(agent-shell :which-key "OpenCode")
    "pa"  '(project-remember-projects-under :which-key "discover projects")
    "pF"  '(project-forget-project :which-key "forget project")

    "s"   '(:ignore t :which-key "search")
    "sp"  '(consult-ripgrep :which-key "search project")
    "ss"  '(consult-line :which-key "search buffer")
    "si"  '(consult-imenu :which-key "buffer symbols")

    "c"   '(:ignore t :which-key "code")
    "cd"  '(xref-find-definitions :which-key "definition")
    "cR"  '(xref-find-references :which-key "references")
    "cr"  '(eglot-rename :which-key "rename")
    "ca"  '(eglot-code-actions :which-key "code actions")
    "cf"  '(eglot-format-buffer :which-key "format buffer")
    "cx"  '(consult-flymake :which-key "diagnostics")

    "w"   '(:keymap evil-window-map :which-key "windows")

    "t"   '(:ignore t :which-key "terminals / toggles")
    "tg"  '(ghostel :which-key "open terminal")
    "tn"  '(ghostel-new :which-key "new terminal")
    "tl"  '(ghostel-list-buffers :which-key "pick terminal")
    "tp"  '(spacious-padding-mode :which-key "toggle spacious padding")
    "tt"  '(treemacs :which-key "file tree")

    "q"   '(:ignore t :which-key "sessions")
    "ql"  '(easysession-switch-to :which-key "switch session")
    "qs"  '(easysession-save :which-key "save session as")
    "qr"  '(easysession-rename :which-key "rename session")
    "qd"  '(easysession-delete :which-key "delete session")

    "g"   '(:ignore t :which-key "git")
    "gg" '(magit-status :which-key "status")
    "g/" '(magit-dispatch :which-key "Git commands")
    
    "h"   '(:keymap help-map :which-key "help")
    "m"   '(:ignore t :which-key "local leader"))

  (general-create-definer my/local-leader
    :states '(normal visual motion)
    :prefix "SPC m")

  (my/local-leader
    :keymaps 'emacs-lisp-mode-map
    "e" '(eval-defun :which-key "evaluate definition")
    "b" '(eval-buffer :which-key "evaluate buffer"))

  (my/local-leader
    :keymaps 'ghostel-mode-map
    "c" '(ghostel-copy-mode :which-key "copy mode")
    "s" '(consult-line :which-key "search scrollback")
    "n" '(ghostel-next-prompt :which-key "next prompt")
    "p" '(ghostel-previous-prompt :which-key "previous prompt"))

  (my/local-leader
    :keymaps 'agent-shell-mode-map
    "m" '(agent-shell-set-session-mode :which-key "choose agent mode")
    "c" '(agent-shell-cycle-session-mode :which-key "cycle agent mode")
    "v" '(agent-shell-set-session-model :which-key "choose model")
    "e" '(agent-shell-set-session-thought-level :which-key "reasoning effort")
    "o" '(agent-shell-other-buffer :which-key "switch shell / viewport")
    "i" '(agent-shell-interrupt :which-key "interrupt agent")
    "p" '(agent-shell-jump-to-latest-permission-button-row :which-key "jump to permission"))

  (my/local-leader
    :keymaps '(agent-shell-viewport-view-mode-map agent-shell-viewport-edit-mode-map)
    "m" '(agent-shell-viewport-set-session-mode :which-key "choose agent mode")
    "c" '(agent-shell-viewport-cycle-session-mode :which-key "cycle agent mode")
    "v" '(agent-shell-viewport-set-session-model :which-key "choose model")
    "e" '(agent-shell-viewport-set-session-thought-level :which-key "reasoning effort")
    "o" '(agent-shell-other-buffer :which-key "switch shell / viewport"))

  (my/local-leader
    :keymaps 'agent-shell-viewport-view-mode-map
    "i" '(agent-shell-viewport-interrupt :which-key "interrupt agent")))

;; matching pairs/delimiter handling
(use-package elec-pair
  :ensure nil
  :commands (electric-pair-mode
             electric-pair-local-mode
             electric-pair-delete-mode)

  :hook (after-init . electric-pair-mode))


;; nerd-icons
(use-package nerd-icons)

;; ligature
(use-package ligature
  :config
  (ligature-set-ligatures 't '("www" "**" "***" "**/" "*>" "*/" "\\\\" "\\\\\\"
                               "{-" "[]" "::" ":::" ":=" "!!" "!=" "!==" "-}"
                               "--" "---" "-->" "->" "->>" "-<" "-<<" "-~"
                               "#{" "#[" "##" "###" "####" "#(" "#?" "#_" "#_("
                               ".-" ".=" ".." "..<" "..." "?=" "??" ";;" "/*"
                               "/**" "/=" "/==" "/>" "//" "///" "&&" "||" "||="
                               "|=" "|>" "^=" "$>" "++" "+++" "+>" "=:=" "=="
                               "===" "==>" "=>" "=>>" "<=" "=<<" "=/=" ">-" ">="
                               ">=>" ">>" ">>-" ">>=" ">>>" "<*" "<*>" "<|" "<|>"
                               "<$" "<$>" "<!--" "<-" "<--" "<->" "<+" "<+>" "<="
                               "<==" "<=>" "<=<" "<>" "<<" "<<-" "<<=" "<<<" "<~"
                               "<~~" "</" "</>" "~@" "~-" "~>" "~~" "~~>" "%%"))

  (global-ligature-mode t))

;; doom-modeline
(use-package doom-modeline
  :hook (after-init . doom-modeline-mode)

  :custom
  (doom-modeline-icon t)
  (doom-modeline-major-mode-icon t)
  (doom-modeline-buffer-file-name-style 'auto)
  (doom-modeline-minor-modes nil)
  (doom-modeline-enable-buffer-position t)
  (doom-modeline-modal t)
  (doom-modeline-battery t)
  (doom-modeline-buffer-encoding nil))

;; themes
(use-package doom-themes
  :demand t
  :config
  (add-to-list 'custom-theme-load-path "~/custom-emacs-config/themes/")
  (load-theme 'doom-gruvbox-material t))

;; Pad the window UI without insetting the tab strip from the frame edges.
(use-package spacious-padding
  :hook (after-init . spacious-padding-mode)
  :config
  ;; Spacious Padding hides dividers wider than one pixel.
  (setopt spacious-padding-widths
          (plist-put (plist-put (copy-sequence spacious-padding-widths)
                                :internal-border-width 0)
                     :right-divider-width 1))
  (custom-theme-set-faces 'user
                          '(window-divider ((t (:inherit shadow)))))
  (window-divider-mode 1))

;; Startup dashboard with recent files, project.el projects, and bookmarks.
(use-package dashboard
  :demand t
  :custom
  (dashboard-startup-banner 'official)
  (dashboard-banner-logo-title "Welcome back")
  (dashboard-center-content t)
  (dashboard-items '((recents . 5)
                     (projects . 5)
                     (bookmarks . 5)))
  (dashboard-projects-backend 'project-el)
  :config
  (dashboard-setup-startup-hook))

;; tree-sitter
(use-package treesit-auto
  :demand t
  :custom
  ;; Grammars are supplied by Nix rather than compiled interactively.
  (treesit-auto-install nil)
  :config
  (treesit-auto-add-to-auto-mode-alist 'all)
  (global-treesit-auto-mode))

;; Language Server Protocol. Eglot is built into Emacs 29+; the language
;; servers themselves must be installed separately and available on PATH.
(use-package eglot
  :ensure nil
  :commands (eglot eglot-ensure eglot-format-buffer eglot-rename
                   eglot-code-actions eglot-code-actions-organize-imports)
  :hook ((rust-mode . eglot-ensure)
         (rust-ts-mode . eglot-ensure)
         (python-mode . eglot-ensure)
         (python-ts-mode . eglot-ensure)
         (c-mode . eglot-ensure)
         (c-ts-mode . eglot-ensure)
         (c++-mode . eglot-ensure)
         (c++-ts-mode . eglot-ensure)
         (js-mode . eglot-ensure)
         (js-ts-mode . eglot-ensure)
         (typescript-mode . eglot-ensure)
         (typescript-ts-mode . eglot-ensure)
         (nix-mode . eglot-ensure)
         (nix-ts-mode . eglot-ensure))
  :bind (("C-c l r" . eglot-rename)
         ("C-c l a" . eglot-code-actions)
         ("C-c l o" . eglot-code-actions-organize-imports)
         ("C-c l f" . eglot-format-buffer))
  :config
  ;; Explicit server choices take precedence over Eglot's default mappings.
  (add-to-list 'eglot-server-programs
               '((python-mode python-ts-mode)
                 . ("basedpyright-langserver" "--stdio")))
  (add-to-list 'eglot-server-programs
               '((c-mode c-ts-mode c++-mode c++-ts-mode) . ("clangd")))
  (add-to-list 'eglot-server-programs
               '((rust-ts-mode rust-mode) . ("rust-analyzer")))
  (add-to-list 'eglot-server-programs
               '((nix-mode nix-ts-mode) . ("nil"))))

;; These modes cover files when the corresponding built-in tree-sitter mode is
;; unavailable or not selected by treesit-auto.
(use-package rust-mode
  :mode "\\.rs\\'")

(use-package typescript-mode
  :mode "\\.tsx?\\'")

(use-package nix-mode
  :mode "\\.nix\\'")

;; centaur-tabs (prettier tabs)
(use-package centaur-tabs
  :demand t
  :custom
  (centaur-tabs-style "alternate")
  (centaur-tabs-height 32)
  (centaur-tabs-icon-type 'nerd-icons)
  (centaur-tabs-set-icons t)
  (centaur-tabs-set-modified-marker t)
  :config
  (dolist (prefix '("*Messages*" "*Warnings*" "*Async-native-compile-log*"
                    "*scratch*" "*dashboard*" "*envrc-"))
    (add-to-list 'centaur-tabs-excluded-prefixes prefix))
  ;; Apply these exclusions to the tab list, not just to the current buffer's strip.
  (setq centaur-tabs-buffer-list-function
        (lambda ()
          (seq-remove
           (lambda (buffer)
             (and (not (buffer-file-name buffer))
                  (seq-some (lambda (prefix)
                              (string-prefix-p prefix (buffer-name buffer)))
                            centaur-tabs-excluded-prefixes)))
           (centaur-tabs-buffer-list))))
  ;; Use one background for the tab line and the space beyond the last tab.
  (setq centaur-tabs-background-color
        (face-background 'centaur-tabs-unselected nil 'default))
  (centaur-tabs-headline-match)
  (centaur-tabs-mode 1)

  :bind
  ("C-<prior>" . 'centaur-tabs-backward)
  ("C-<next>" . 'centaur-tabs-forward))

;; treemacs (file tree)
(use-package treemacs
  :ensure t
  :defer t
  :init
  (with-eval-after-load 'winum
    (define-key winum-keymap (kbd "M-0") #'treemacs-select-window))

  :config
  (progn
    (setq treemacs-collapse-dirs 3)))

(use-package treemacs-nerd-icons
  :ensure t
  :config
  (treemacs-nerd-icons-config))

;; code folding
(use-package kirigami
  :commands (kirigami-open-fold
             kirigami-open-fold-rec
             kirigami-close-fold
             kirigami-toggle-fold
             kirigami-open-folds
             kirigami-close-folds-except-current
             kirigami-close-folds)
  :bind
  (("C-c z o" . kirigami-open-fold)          ; Open fold at point
   ("C-c z O" . kirigami-open-fold-rec)      ; Open fold recursively
   ("C-c z r" . kirigami-open-folds)         ; Open all folds
   ("C-c z c" . kirigami-close-fold)         ; Close fold at point
   ("C-c z m" . kirigami-close-folds)        ; Close all folds
   ("C-c z a" . kirigami-toggle-fold)))      ; Toggle fold at point      

;; which-key
(use-package which-key
  :ensure t
  :config
  (which-key-mode 1))

;; Apheleia is available on demand; formatting on save is not enabled.
(use-package apheleia
  :ensure t
  :commands (apheleia-mode
              apheleia-global-mode))

;; Save sessions periodically and on exit; leave startup to the dashboard.
(use-package easysession
  :demand t
  :custom
  (easysession-save-interval 60)
  (easysession-switch-to-save-session t)
  (easysession-setup-load-session nil)
  :config
  ;; Remember the last named session for manual session switching.
  (add-to-list 'savehist-additional-variables
               'easysession--current-session-name)
  (easysession-setup))

;; git handling
(use-package magit
  :commands (magit-status magit-dispatch))

;; Keep the editor visible when opening terminals or agent sessions.
(add-to-list 'display-buffer-alist
             '((derived-mode . ghostel-mode)
               (display-buffer-reuse-window display-buffer-in-side-window)
               (side . bottom)
               (window-height . 0.30)))
(add-to-list 'display-buffer-alist
             '((derived-mode agent-shell-mode
                             agent-shell-viewport-view-mode
                             agent-shell-viewport-edit-mode)
               (display-buffer-reuse-window display-buffer-in-side-window)
               (side . right)
               (window-width . 0.42)))

;; Keep the native module across Straight package rebuilds.
(use-package ghostel
  :commands (ghostel ghostel-new ghostel-list-buffers)
  :custom
  (ghostel-module-directory (expand-file-name "ghostel/" user-emacs-directory)))

(use-package evil-ghostel
  :after (ghostel evil)
  :hook (ghostel-mode . evil-ghostel-mode))

;; Use the OpenCode v2 executable supplied by the Nix profile.
(use-package agent-shell
  :commands (agent-shell agent-shell-send-dwim)
  :init
  (setq agent-shell-preferred-agent-config 'opencode
        agent-shell-opencode-acp-command '("opencode2" "acp")))
