;;; init.el --- Emacs configuration -*- lexical-binding: t; -*-

;; macOS GUI Emacs PATH fix
;; This allows external processes like ripgrep to be used too 
(when (eq system-type 'darwin)
  (dolist (path '("/usr/local/bin" "/opt/homebrew/bin"))
    (add-to-list 'exec-path path)
    (setenv "PATH"
            (concat path ":" (getenv "PATH")))))

;; Startup Splash Screen Every Time (Client Mode)
(add-hook 'server-after-make-frame-hook #'about-emacs)

(defun my/fix-pgtk()
  "Improve pgtk responsiveness on graphical windows"
  (when (display-graphic-p)
    (when (boundp 'pgtk-wait-for-event-timeout)
      (setq pgtk-wait-for-event-timeout 0.001
            pgtk-use-im-context nil))))

(add-hook 'server-after-make-frame-hook #'my/fix-pgtk)

(tool-bar-mode -1)
(menu-bar-mode -1)
(scroll-bar-mode -1)
(blink-cursor-mode -1)

(desktop-save-mode 1)

(repeat-mode 1)
(global-so-long-mode 1)

;; Skip font stuff while typing
(setq redisplay-skip-fontification-on-input t)

;; Prevent tab characters
(setq-default indent-tabs-mode nil)

;; Good for lsp stuff
(setq read-process-output-max (* 4 1024 1024)) ; 4MB
(setq gc-cons-threshold (* 64 1024 1024))

;; No Duplicates in Kill Ring
(setq kill-do-not-save-duplicates t)

;; Save existing clipboard content into kill ring before overwriting
(setq save-interprogram-paste-before-kill t)

;; Auto chmod on save
(add-hook 'after-save-hook
          #'executable-make-buffer-file-executable-if-script-p)

;; Save window layout after ctrl-x 1
(winner-mode +1)

(global-hl-line-mode 1)

(defun toggle-delete-other-windows ()
  "Delete other windows in frame if any, or restore previous window config."
  (interactive)
  (if (and winner-mode
           (equal (selected-window) (next-window)))
      (winner-undo)
    (delete-other-windows)))

(global-set-key (kbd "C-x 1") #'toggle-delete-other-windows)
(global-set-key (kbd "M-z") #'zap-up-to-char)

;; Global line numbers
(setq display-line-numbers-type 'relative)
(global-display-line-numbers-mode 1)

(setq next-screen-context-lines 10)

;; Font
(if (eq system-type 'windows-nt)
    (set-face-attribute 'default nil :font "JetBrainsMono NF-12.0")
  (add-to-list 'default-frame-alist
               '(font . "JetBrainsMono Nerd Font-12")))

;; (setq fast-but-imprecise-scrolling t)

(setq custom-file (expand-file-name "custom.el" user-emacs-directory))

;; Load the custom file if it exists, but don't throw an error if it doesn't
(when (file-exists-p custom-file)
  (load custom-file))

;; Show startup time and garbage collections
(add-hook 'emacs-startup-hook
          (lambda ()
            (message "Emacs loaded in %.2f seconds with %d garbage collections."
                     (float-time
                      (time-subtract after-init-time before-init-time))
                     gcs-done)))

(defun open-init-file ()
  "This function opens the init.el file."
  (interactive)
  (find-file user-init-file))

(global-set-key (kbd "C-c e") #'open-init-file)

(defvar highlight-codetags-keywords
  '(("\\<\\(TODO\\|FIXME\\|BUG\\|XXX\\)\\>" 1 font-lock-warning-face prepend)
    ("\\<\\(NOTE\\|HACK\\)\\>" 1 font-lock-doc-face prepend)))

(define-minor-mode highlight-codetags-local-mode
  "Highlight codetags like TODO, FIXME..."
  :global nil
  (if highlight-codetags-local-mode
      (font-lock-add-keywords nil highlight-codetags-keywords)
    (font-lock-remove-keywords nil highlight-codetags-keywords))

  ;; Fontify the current buffer
  (when (bound-and-true-p font-lock-mode)
    (if (fboundp 'font-lock-flush)
        (font-lock-flush)
      (with-no-warnings (font-lock-fontify-buffer)))))

(add-hook 'prog-mode-hook #'highlight-codetags-local-mode)
(put 'narrow-to-region 'disabled nil)

(make-directory "~/.emacs.d/autosaves" t)
(make-directory "~/.emacs.d/backups" t)
(make-directory "~/.emacs.d/lock-files" t)

(setq backup-directory-alist
      `((".*" . ,(expand-file-name "~/.emacs.d/backups"))))

(setq auto-save-file-name-transforms
      `((".*" ,(expand-file-name "~/.emacs.d/autosaves/") t)))

(setq lock-file-name-transforms
      `((".*" ,(expand-file-name "~/.emacs.d/lock-files/") t)))

(setq vc-handled-backends
      (remove 'SVN vc-handled-backends))

(add-to-list 'load-path
             (expand-file-name "custom-files" user-emacs-directory))
(require 'simpc-mode)
(add-to-list 'auto-mode-alist '("\\.[hc]\\(pp\\)?\\'" . simpc-mode))

;; Package Management
(require 'package)

(setq package-archives
      '(("gnu"    . "https://elpa.gnu.org/packages/")
        ("nongnu" . "https://elpa.nongnu.org/nongnu/")
        ("melpa stable"  . "https://stable.melpa.org/packages/")
	("melpa" . "https://melpa.org/packages/")))

(setq package-archive-priorities
      '(("gnu" . 10)
	("nongnu" . 5)
	("melpa stable" . 3)
	("melpa" . 0)))
(setq package-install-upgrade-built-in t)
(package-initialize)

(unless package-archive-contents
  (package-refresh-contents))

(unless (package-installed-p 'use-package)
  (package-install 'use-package))

(require 'use-package)
(setq use-package-always-ensure t)

;; (use-package catppuccin-theme
;;   :pin "melpa"
;;   :init
;;   (setq catppuccin-flavor 'mocha))
;; :config
;; (load-theme 'catppuccin t))	     
;; (load-theme 'modus-vivendi)
;;(load-theme 'catppucin)
(use-package doom-themes
  :pin "melpa")
(load-theme 'doom-one)

;; Force transient from archive if stuck on old built-in
(unless (assq 'transient package-alist)
  (package-refresh-contents)
  (package-install 'transient))

(use-package transient
  :pin "melpa stable"
  :defer t)

(use-package magit
  :defer t)

(use-package diff-hl
  :hook ((dired-mode . diff-hl-dired-mode)
	 (magit-pre-refresh . diff-hl-magit-pre-refresh)
	 (magit-post-refresh . diff-hl-magit-post-refresh))
  :config
  (global-diff-hl-mode 1)
  (unless (display-graphic-p)
    (diff-hl-margin-mode 1)))

(use-package corfu
  :custom
  (corfu-cycle t)
  (corfu-auto t)
  (corfu-auto-delay 0.2)
  (corfu-auto-prefix 3)
  (corfu-preview-current nil)
  (corfu-preselect 'prompt)
  (corfu-quit-no-match 'separator)
  (corfu-on-exact-match nil)
  :bind
  (:map corfu-map
        ("<tab>"     . corfu-next)
        ("<backtab>" . corfu-previous)
        ("<escape>"  . corfu-quit)
        ("<return>"  . corfu-insert)
        ("C-g"       . corfu-quit))
  :init
  (global-corfu-mode)
  (corfu-history-mode)
  (corfu-popupinfo-mode))

(use-package prescient
  :config
  (prescient-persist-mode 1))

(use-package cape
  :init
  (add-to-list 'completion-at-point-functions #'cape-file 80)
  (add-to-list 'completion-at-point-functions #'cape-dabbrev 85)
  (add-to-list 'completion-at-point-functions #'cape-keyword 90))

(use-package orderless
  :custom
  (completion-styles '(orderless basic))
  (completion-category-overrides
   '((file (styles basic partial-completion))
     (eglot-capf (styles eglot--dumb-flex basic)))))

(use-package nerd-icons
  :pin "melpa")
(use-package nerd-icons-corfu
  :after corfu
  :config
  (add-to-list 'corfu-margin-formatters
	       #'nerd-icons-corfu-formatter))
(use-package nerd-icons-dired
  :hook (dired-mode . nerd-icons-dired-mode))

(use-package vertico
  :init (vertico-mode)
  :custom
  (vertico-cycle t))

(use-package marginalia
  :init
  (marginalia-mode))

(use-package consult
  :config
  (setq consult-project-function #'projectile-project-root)
  :bind
  (("C-x b"     . consult-buffer)
   ("M-y"       . consult-yank-pop)
   ("C-c s b"   . consult-line)
   ("C-c s p"   . consult-ripgrep)
   ("C-c s i"   . consult-imenu)
   ("C-c s I"   . consult-imenu-multi)
   ("C-c s f"   . consult-find)
   ("C-c s m"   . consult-mark)
   ("C-c s o"   . consult-outline)
   ("C-c s r"   . consult-recent-file)
   ("M-g g"     . consult-goto-line))
  :init
  (setq xref-show-xrefs-function #'consult-xref
        xref-show-definitions-function #'consult-xref))

(use-package nerd-icons-completion
  :after marginalia
  :config
  (nerd-icons-completion-mode)
  (add-hook 'marginalia-mode-hook
	    #'nerd-icons-completion-marginalia-setup))

(unless (eq system-type 'windows-nt)
  (use-package ghostel
    :pin "melpa")
  (global-set-key (kbd "C-c /") #'ghostel))

(setq treesit-font-lock-level 3) 
(setq treesit-language-source-alist
      '((javascript . ("https://github.com/tree-sitter/tree-sitter-javascript"))
        (typescript . ("https://github.com/tree-sitter/tree-sitter-typescript" "master" "typescript/src"))
        (tsx        . ("https://github.com/tree-sitter/tree-sitter-typescript" "master" "tsx/src"))
        (css        . ("https://github.com/tree-sitter/tree-sitter-css"))
        (html       . ("https://github.com/tree-sitter/tree-sitter-html"))
        (json       . ("https://github.com/tree-sitter/tree-sitter-json"))
	(c          . ("https://github.com/tree-sitter/tree-sitter-c"))
	(cpp        . ("https://github.com/tree-sitter/tree-sitter-cpp"))
	(graphql    . ("https://github.com/bkegley/tree-sitter-graphql" :copy-queries t))
	(jsdoc      . ("https://github.com/tree-sitter/tree-sitter-jsdoc"))
        (go         . ("https://github.com/tree-sitter/tree-sitter-go"))
        (rust       . ("https://github.com/tree-sitter/tree-sitter-rust"))))

(require 'treesit-x)

;; The GraphQL highlight query uses these two capture names, which aren't
;; currently in Emacs 31's generic mapping.
(add-to-list
 'treesit-generic-mode-font-lock-map
 '("@parameter" . "@font-lock-variable-name-face"))

(add-to-list
 'treesit-generic-mode-font-lock-map
 '("@float" . "@font-lock-number-face"))

;; Install any missing grammars automatically
(mapc #'treesit-install-language-grammar
      (seq-filter
       (lambda (lang)
         (not (treesit-language-available-p lang)))
       (mapcar #'car treesit-language-source-alist)))

(defun my-c-large-file-settings ()
  (when (> (buffer-size) (* 5 1024 1024))
    ;; Reduce expensive fontification.
    (setq-local treesit-font-lock-feature-list
                '((comment)
                  (string)
                  (function)))
    (treesit-font-lock-recompute-features)))

(add-hook 'c-ts-mode-hook #'my-c-large-file-settings)

(defconst my-tsx-void-tags
  '("area" "base" "br" "col" "embed"
    "hr" "img" "input" "link" "meta"
    "param" "source" "track" "wbr"))

;; (defun my-tsx-auto-close-tag ()
;;   "Automatically insert a closing JSX tag after typing `>'."
;;   (when (and (derived-mode-p 'tsx-ts-mode)
;;              (eq last-command-event ?>))
;;     (let ((node (treesit-node-at (1- (point)) 'tsx)))
;;       (while (and node
;;                   (not (member (treesit-node-type node)
;;                                '("jsx_opening_element"
;;                                  "jsx_self_closing_element"))))
;;         (setq node (treesit-node-parent node)))

;;       (when (and node
;;                  (string= (treesit-node-type node)
;;                           "jsx_opening_element"))
;;         (when-let* ((name-node
;;                      (treesit-node-child-by-field-name node "name"))
;;                     (tag-name
;;                      (treesit-node-text name-node t)))
;;           (unless (member tag-name my-tsx-void-tags)
;;             (save-excursion
;;               (insert "</" tag-name ">"))))))))

(defun my-tsx-auto-close-tag ()
  "Automatically insert a closing JSX tag when one is expected."
  (when (and (derived-mode-p 'tsx-ts-mode)
             (eq last-command-event ?>)
             (= (prefix-numeric-value current-prefix-arg) 1))
    (when-let* ((node (treesit-node-at (1- (point)) 'tsx))
                (parent (treesit-node-parent node)))
      (when (and (string= (treesit-node-type node) ">")
                 (string= (treesit-node-type parent)
                          "jsx_opening_element"))
        (let ((ancestor (treesit-node-parent parent)))
          ;; Check whether an ancestor contains a syntax error.
          (while (and ancestor
                      (not (string= (treesit-node-type ancestor)
                                    "ERROR")))
            (setq ancestor (treesit-node-parent ancestor)))

          ;; Only insert a closing tag when an ERROR ancestor exists.
          (when ancestor
            (when-let* ((name-node
                         (treesit-node-child-by-field-name parent "name"))
                        (tag-name
                         (treesit-node-text name-node t)))
              (save-excursion
                (insert "</" tag-name ">")))))))))

(add-hook 'tsx-ts-mode-hook
          (lambda ()
            (add-hook 'post-self-insert-hook
                      #'my-tsx-auto-close-tag
                      nil t)))

(defun my-tsx--between-empty-tags-p ()
  "Return non-nil when point is between an empty pair of JSX tags."
  (when (derived-mode-p 'tsx-ts-mode)
    (let ((node (treesit-node-at
                 (max (point-min) (1- (point)))
                 'tsx)))

      ;; Find the containing JSX element.
      (while (and node
                  (not (string= (treesit-node-type node)
                                "jsx_element")))
        (setq node (treesit-node-parent node)))

      (when node
        (let ((open-tag
               (treesit-node-child-by-field-name node "open_tag"))
              (close-tag
               (treesit-node-child-by-field-name node "close_tag")))

          (and open-tag
               close-tag

               ;; Point must be between the opening and closing tags.
               (>= (point) (treesit-node-end open-tag))
               (<= (point) (treesit-node-start close-tag))

               ;; There can't already be content between them.
               (string-match-p
                "\\`[[:space:]]*\\'"
                (buffer-substring-no-properties
                 (treesit-node-end open-tag)
                 (treesit-node-start close-tag)))))))))


(defun my-tsx-newline ()
  "Insert a JSX-aware newline in `tsx-ts-mode'."
  (interactive)

  (if (my-tsx--between-empty-tags-p)

      ;; <div>|</div>
      (progn
        ;; First create the final structure:
        ;;
        ;; <div>
        ;;
        ;; </div>
        ;;
        (newline 2)

        ;; We're now on the closing-tag line.
        (indent-according-to-mode)

        ;; Move back to the empty inner line.
        (forward-line -1)
        (indent-according-to-mode))

    ;; Normal newline everywhere else.
    (newline)
    (indent-according-to-mode)))

(with-eval-after-load 'typescript-ts-mode
  (define-key tsx-ts-mode-map
              (kbd "RET")
              #'my-tsx-newline))

(use-package graphql-ts-mode
  :mode ("\\.graphql\\'" "\\.gql\\'"))

(defun my-graphql-ts-indent-rules ()
  "Get GraphQL indentation rules from `graphql-ts-mode'."
  (with-temp-buffer
    (delay-mode-hooks
      (graphql-ts-mode))
    (copy-tree
     (assoc 'graphql treesit-simple-indent-rules))))

(defvar-local my-tsx--graphql-ready nil
  "Non-nil once GraphQL injection is installed in this TSX buffer.")

(defun my-tsx-graphql-setup ()
  "Use GraphQL Tree-sitter highlighting inside gql tagged templates."
  (when (and (not my-tsx--graphql-ready)
             (treesit-ready-p 'graphql t))
    (setq my-tsx--graphql-ready t)
    (remove-hook 'after-change-functions #'my-tsx-graphql--after-change t)

    ;; ------------------------------------------------------------
    ;; 1. Parse gql`...` as GraphQL
    ;; ------------------------------------------------------------

    (setq-local
     treesit-range-settings
     (append
      treesit-range-settings
      (treesit-range-rules
       :embed 'graphql
       :host 'tsx
       :local t
       :offset '(1 . -1)

       '(((call_expression
           function: (identifier) @_tag
           arguments: (template_string) @graphql)
          (:eq? @_tag "gql"))))))

    (when-let* ((graphql-indent-rules
                 (my-graphql-ts-indent-rules)))
      (setq-local
       treesit-simple-indent-rules
       (cons graphql-indent-rules
             (seq-remove
              (lambda (rules)
                (eq (car rules) 'graphql))
              treesit-simple-indent-rules))))

    ;; ------------------------------------------------------------
    ;; 2. Use the GraphQL grammar's own highlights.scm
    ;; ------------------------------------------------------------

    (when-let* ((query
                 (treesit-generic-mode-font-lock-query 'graphql)))

      (setq-local
       treesit-font-lock-settings
       (append
        treesit-font-lock-settings

        (treesit-font-lock-rules
         :language 'graphql
         :feature 'graphql
         :override t
         query)))

      ;; Make our GraphQL feature active.
      (setq-local
       treesit-font-lock-feature-list
       (treesit-merge-font-lock-feature-list
        treesit-font-lock-feature-list
        '((graphql)))))

    (treesit-font-lock-recompute-features)
    (treesit-update-ranges)
    (font-lock-flush)))

(defun my-tsx-graphql--after-change (beg end _len)
  "Install GraphQL injection once a gql tag is typed."
  (when (save-excursion
          (goto-char (max (point-min) (- beg 3)))
          (search-forward "gql`" (min (point-max) (+ end 3)) t))
    (my-tsx-graphql-setup)))

(defun my-tsx-graphql-init ()
  "Install GraphQL injection now, or the first time a gql tag appears."
  (if (save-excursion
        (goto-char (point-min))
        (search-forward "gql`" nil t))
      (my-tsx-graphql-setup)
    (add-hook 'after-change-functions #'my-tsx-graphql--after-change nil t)))

(add-hook 'tsx-ts-mode-hook #'my-tsx-graphql-init)

;; Remap old modes to tree-sitter modes
(setq major-mode-remap-alist
      '((javascript-mode . tsx-ts-mode)
	(js-ts-mode      . tsx-ts-mode)
        (typescript-mode . typescript-ts-mode)
        (css-mode        . css-ts-mode)
        (json-mode       . json-ts-mode)
	(c++-mode        . c++-ts-mode)))

(defun my/rust-analyzer-contact (_interactive _project)
  "Configure rust-analyzer for Cargo projects or standalone files."
  (if (or (not buffer-file-name)
          (locate-dominating-file buffer-file-name "Cargo.toml")
          (locate-dominating-file buffer-file-name "rust-project.json"))
      '("rust-analyzer")
    `("rust-analyzer"
      :initializationOptions
      (:linkedProjects [,(expand-file-name buffer-file-name)]))))

;; Hook eglot into ts modes
(use-package eglot
  :ensure nil  ;; built-in
  :hook ((tsx-ts-mode        . eglot-ensure)
         (typescript-ts-mode . eglot-ensure)
	 (js-ts-mode         . eglot-ensure)
         (rust-ts-mode       . eglot-ensure))
  :custom
  (eglot-autoshutdown t)
  (eglot-send-changes-idle-time 0.8)
  (eglot-code-action-indications '(eldoc-hint))
  (eldoc-idle-delay 0.8)
  ;;  (flymake-no-changes-timeout 1.0)
  :config
  (dolist (capability '(:documentOnTypeFormattingProvider
                        :inlayHintProvider))
    (add-to-list 'eglot-ignored-server-capabilities capability))
  (add-to-list 'eglot-server-programs
               '(((js-ts-mode :language-id "javascript")
                  (typescript-ts-mode :language-id "typescript")
		  (tsx-ts-mode :language-id "javascriptreact"))
                 . ("tsc" "--lsp" "--stdio")))
  (add-to-list 'eglot-server-programs
               '((rust-ts-mode rust-mode)
                 . my/rust-analyzer-contact))
  (setq eglot-events-buffer-config '(:size 0 :format short)))

;; Eslint for javascript projects
;; (use-package flymake-eslint
;;   :pin "melpa"
;;   :after (eglot project)
;;   :init
;;   (setq flymake-eslint-executable-name "eslint_d")
;;   :preface
;;   (defun my/flymake-eslint-enable()
;;     "Enable flymake-eslint after eglot has intialized."
;;     (when (derived-mode-p 'js-ts-mode 'tsx-ts-mode)
;;       (flymake-eslint-enable)))
;;   :hook
;;   ;; (jtsx-jsx-mode . flymake-eslint-enable)
;;   ;; (js-ts-mode    . flymake-eslint-enable))
;;   (eglot-managed-mode . my/flymake-eslint-enable))

;; Diagnostics: use Flycheck instead of Flymake for Eglot-managed buffers.
;; Flycheck 39+ includes its own Eglot bridge; no separate flycheck-eglot
;; or flymake-eslint package is needed.
(use-package flycheck
  :pin "nongnu"
  :after eglot
  :custom
  ;; Combine Eglot diagnostics with the command-line ESLint checker.
  ;; Set this to t to test Eglot-only diagnostics for maximum responsiveness.
  (flycheck-eglot-exclusive nil)
  ;; Keep the eslint_d workflow from the previous flymake-eslint setup.
  (flycheck-javascript-eslint-executable "eslint_d")
  ;; Avoid checking immediately every time a newline is inserted.
  (flycheck-check-syntax-automatically '(save idle-change mode-enabled))
  (flycheck-idle-change-delay 1.0)
  :config
  ;; The bridge enables Flycheck and disables Flymake in Eglot buffers.
  (global-flycheck-eglot-mode 1))

(use-package htmlize
  :pin "melpa")

;; Eslint formatting for javascript projects
(use-package apheleia
  :config
  (apheleia-global-mode +1)
  (setf (alist-get 'eslint-fix apheleia-formatters)
        '("eslint_d" "--fix-to-stdout" "--stdin" "--stdin-filename" filepath))
  (setf (alist-get 'tsx-ts-mode apheleia-mode-alist) '(eslint-fix))
  (setf (alist-get 'js-ts-mode apheleia-mode-alist) '(eslint-fix)))

(use-package dumb-jump
  :init
  (add-hook 'xref-backend-functions #'dumb-jump-xref-activate)
  :config
  (setq dumb-jump-force-searcher 'rg))

(use-package dotenv-mode
  :defer t
  :mode ("\\.env\\..*\\'" . dotenv-mode)
  :config
  (add-hook 'dotenv-mode-hook
	    (lambda()
	      (setq imenu-generic-expression
		    '(("Variables" "^[[:space:]]*\\([A-Za-z0-9_]+\\)[[:space:]]*=" 1))))))

(use-package yasnippet
  :config
  (yas-global-mode 1))

(use-package which-key
  :init
  (which-key-mode))

(with-eval-after-load 'which-key
  (which-key-add-key-based-replacements
    "C-c s" "Search"
    "C-c m" "Multiple cursors"
    "C-c p" "Projectile"))

(use-package editorconfig
  :ensure nil
  :config
  (editorconfig-mode 1))

;; (use-package smartparens
;;   :defer t)
;; (add-hook 'prog-mode-hook #'smartparens-mode)
(electric-pair-mode 1)

(defun my/add-jsdoc-in-typescript-ts-mode ()
  "Add jsdoc treesitter rules to typescript as a host language."
  ;; I copied this code from js.el (js-ts-mode), with minimal modifications.
  (when (treesit-ready-p 'tsx)
    (when (treesit-ready-p 'jsdoc t)
      
      (setq-local
       treesit-range-settings
       (append
        treesit-range-settings
        (treesit-range-rules
         :embed 'jsdoc
         :host 'tsx
         :local t
         `(((comment) @capture (:match ,(rx bos "/**") @capture))))))
      (setq-local c-ts-common--comment-regexp (rx (or "comment" "line_comment" "block_comment" "description")))

      (defvar my/treesit-font-lock-settings-jsdoc
        (treesit-font-lock-rules
         :language 'jsdoc
         :override t
         :feature 'document
         '((document) @font-lock-doc-face)

         :language 'jsdoc
         :override t
         :feature 'keyword
         '((tag_name) @font-lock-constant-face)

         :language 'jsdoc
         :override t
         :feature 'bracket
         '((["{" "}"]) @font-lock-bracket-face)

         :language 'jsdoc
         :override t
         :feature 'property
         '((type) @font-lock-type-face)

         :language 'jsdoc
         :override t
         :feature 'definition
         '((identifier) @font-lock-variable-face)
         )
        )
      (setq-local treesit-font-lock-settings
                  (append treesit-font-lock-settings
                          my/treesit-font-lock-settings-jsdoc))

      (treesit-font-lock-recompute-features)
      (treesit-update-ranges)
      (font-lock-flush))))

(add-hook 'tsx-ts-mode-hook #'my/add-jsdoc-in-typescript-ts-mode)

(use-package projectile
  :init
  (projectile-mode +1)
  (setq projectile-project-search-path '("~/Documents/projects"))
  (setq projectile-completion-system 'default)
  :bind-keymap
  ("C-c p" . projectile-command-map))

(use-package expreg
  :ensure t
  :bind (("C-=" . expreg-expand)))

(use-package move-text
  :pin "melpa"
  :config
  (move-text-default-bindings))

(use-package multiple-cursors
  :pin "nongnu"
  :bind
  (("C->" . mc/mark-next-like-this)
   ("C-<" . mc/mark-previous-like-this)
   ("C-c m a" . mc/mark-all-like-this)
   ("C-c m l" . mc/edit-lines)
   ("C-c m n" . mc/skip-to-next-like-this)
   ("C-c m p" . mc/skip-to-previous-like-this)))

(org-babel-do-load-languages
 'org-babel-load-languages
 '((js . t) (C . t) (python . t)))

(setq org-babel-python-command "python3")
(with-eval-after-load 'org
  (setf (alist-get "js" org-src-lang-modes nil nil #'equal)
        'js-ts
        (alist-get "jsx" org-src-lang-modes nil nil #'equal)
        'tsx-ts))

(setq org-src-fontify-natively t)
(setq org-html-htmlize-output-type 'inline-css)

(use-package web-mode
  :mode
  ("\\.njk\\'" . web-mode))

(use-package markdown-mode)

(use-package doom-modeline
  :config
  (doom-modeline-mode 1))

(use-package ripgrep
  :pin "melpa")

(use-package restclient
  :mode ("\\.http\\'" . restclient-mode))

(when (>= emacs-major-version 31)
  (use-package markdown-ts-mode
    :mode ("\\.md\\'" . markdown-ts-mode)))

(use-package go-ts-mode
  :ensure nil
  :mode "\\.go\\'"
  :hook
  (go-ts-mode . eglot-ensure)
  (go-ts-mode . my/go-setup)

  :config
  (defun my/go-setup()
    (setq-local tab-width 4)
    (setq-local indent-tabs-mode t)
    (setq-local go-ts-indent-offset 4)))

(use-package rust-ts-mode
  :ensure nil
  :mode ("\\.rs\\'" . rust-ts-mode)
  :hook (rust-ts-mode . eglot-ensure))

(use-package eldoc-box
  :ensure t
  :bind ("C-c d" . eldoc-box-help-at-point)
  :bind ("C-c D" . eldoc-doc-buffer))

(add-hook 'web-mode-hook
          (lambda ()
            (electric-pair-local-mode -1)))
(defun my-njk-web-mode-setup ()
  (when (and buffer-file-name
             (string-equal (file-name-extension buffer-file-name) "njk"))
    (setq-local web-mode-markup-indent-offset 2)
    (setq-local web-mode-code-indent-offset 2)
    (setq-local web-mode-css-indent-offset 2)))

(add-hook 'web-mode-hook #'my-njk-web-mode-setup)

;; (use-package evil
;;   :pin "melpa"
;;   :init
;;   (setq evil-default-state 'emacs
;;         evil-want-C-u-scroll t
;;         evil-want-C-w-delete nil
;;         evil-want-Y-yank-to-eol t
;;         evil-undo-system 'undo-redo
;;         evil-symbol-word-search t)
;;   :config
;;   (evil-set-initial-state 'prog-mode 'normal)
;;   (evil-mode 1))

(defun restart-graphql ()
  "Restart Graphql"
  (interactive)
  (async-shell-command "bash -ic 'restart_graphql'" "*restart-graphql-log*"))

(defun view-graphql-logs ()
  "Restart Graphql"
  (interactive)
  (async-shell-command "bash -ic 'view_graphql_logs'" "*graphql-logs*"))

(defun restart-template-svc ()
  "Restart Graphql"
  (interactive)
  (async-shell-command "bash -ic 'restart_template'" "*restart-template-log*"))

(defun view-template-svc-logs ()
  "Restart Graphql"
  (interactive)
  (async-shell-command "bash -ic 'view_template_log_emacs'" "*template-logs*"))

(defun fetch-latest-images ()
  "Fetch latest shopfloor images"
  (interactive)
  (let ((default-directory "~/Documents/projects/shopfloor-dev-env/"))
    (async-shell-command
     "node fetch_latest_images.js"
     "*fetch-latest-images*")))

(defun my/install-treesit-grammars ()
  "Install all missing Tree-sitter grammars."
  (interactive)
  (dolist (language treesit-language-source-alist)
    (unless (treesit-language-available-p (car language))
      (treesit-install-language-grammar (car language)))))

(defun my/get-wordle (date)
  "Fetch the wordle for the specified date (YYYY-MM-DD)"
  (interactive
   (list
    (read-string
     "Date (YYYY-MM-DD): "
     (format-time-string "%Y-%m-%d"))))

  (let ((buffer
         (url-retrieve-synchronously
          (format "https://www.nytimes.com/svc/wordle/v2/%s.json" date))))

    (with-current-buffer buffer
      ;; Move past the HTTP headers.
      (goto-char url-http-end-of-headers)
      ;; Turn the JSON response into an Emacs Lisp value.
      (let ((json
             (json-parse-buffer
              :object-type 'alist)))
        ;; Get the value associated with "solution".
        (let ((wordle (alist-get 'solution json)))
          (kill-buffer buffer)
          (message "Solution: %s" wordle)
          wordle)))))

(setq elisp-fontify-semantically t)
(put 'upcase-region 'disabled nil)
(put 'downcase-region 'disabled nil)
