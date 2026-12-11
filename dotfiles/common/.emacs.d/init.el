;; Global Settings

(setopt inhibit-startup-screen t
        make-backup-files nil
        cursor-type 'hbar)

;; Set tab size to 2 for all mode
(setopt indent-tabs-mode nil
        tab-width 2
        standard-indent 2
        treesit-simple-indent-offset 2
        c-basic-offset 2
        c-ts-mode-indent-offset 2
        js-indent-level 2
        lua-ts-indent-offset 2
        perl-indent-level 2
        python-ts-indent-offset 2
        sh-basic-offset 2
        tcl-indent-level 2
        typescript-indent-level 2)

;; my/focus-gui-frame forces to focus the current frame, which is intended for the shortcut usage.
;; For example, script
;;   [ "$(emacsclient -e '(my/focus-gui-frame)' 2>/dev/null)" = 't' ] || emacsclient -a '' -c -n
;; forces to focus the current frame, otherwise launches a new one.
(defun my/focus-gui-frame ()
  (let ((frame (seq-find #'display-graphic-p (frame-list))))
    (when frame
      (select-frame-set-input-focus frame)
      t)))


;; UI adjustment
(defun apply-ui-settings (frame)
  "Apply setting for each frames."
  (select-frame frame)
  (if (display-graphic-p frame)
      (progn
        (menu-bar-mode 1)
        (tool-bar-mode -1)
        (scroll-bar-mode -1)
        (set-fringe-mode 10)
        (set-frame-font "FiraCode Nerd Font-12" nil t)
        (set-frame-parameter frame 'width 100)
        (set-frame-parameter frame 'height 50)
        (setopt frame-title-format "Emacs GUI - %b"))
    (progn
      (menu-bar-mode -1)
      (setopt frame-title-format "Emacs TTY - %b"))))
(apply-ui-settings (selected-frame))
(add-hook 'after-make-frame-functions #'apply-ui-settings)

(column-number-mode 1)
(global-auto-revert-mode 1)

;; Put customize settings to a separated file
(setopt custom-file (expand-file-name "custom.el" user-emacs-directory))
(when (file-exists-p custom-file)
  (load custom-file))

;; Initialize straight.el as the package manager
(defvar bootstrap-version)
(let ((bootstrap-file
       (expand-file-name
        "straight/repos/straight.el/bootstrap.el"
        (or (bound-and-true-p straight-base-dir)
            user-emacs-directory)))
      (bootstrap-version 7))
  (unless (file-exists-p bootstrap-file)
    (with-current-buffer
        (url-retrieve-synchronously
         "https://raw.githubusercontent.com/radian-software/straight.el/develop/install.el"
         'silent 'inhibit-cookies)
      (goto-char (point-max))
      (eval-print-last-sexp)))
  (load bootstrap-file nil 'nomessage))

(straight-use-package 'use-package)
(setopt straight-use-package-by-default t)

(defmacro use-package! (name &rest args)
  `(use-package ,name
     :straight ,(not (or (eq ',name 'emacs)
                         (locate-library (symbol-name name))))
     ,@args))

;; Packages

;; Ace window (https://github.com/abo-abo/ace-window)
(use-package! ace-window
              :init
              (setopt aw-dispatch-always t)
              :bind
              ("M-o" . #'ace-window))

;; Aggressive indent mode (https://github.com/Malabarba/aggressive-indent-mode)
(use-package! aggressive-indent
              :config
              (global-aggressive-indent-mode t))

;; Command log mode (https://github.com/lewang/command-log-mode)
(use-package! command-log-mode
              :config
              (global-command-log-mode t))

;; company-mode (https://company-mode.github.io/)
(use-package! company
              :hook ((c-ts-mode c++-ts-mode) . company-mode)
              :bind ("M-/" . #'company-complete)
              :config
              (setopt company-idle-delay 0.5
                      company-minimum-prefix-length 1
                      ;; Eglot uses the standard 'completion-at-point-functions'
                      company-backends '(company-capf)))

;; Counsel (https://github.com/abo-abo/swiper)
(use-package! counsel
              :after ivy
              :bind (("M-x" . #'counsel-M-x)
	                   ("C-x C-f" . #'counsel-find-file)
	                   ("C-c j" . #'counsel-git-grep)
	                   (:map minibuffer-local-map
	                         ("C-r" . #'counsel-minibuffer-history))))

;; Doom modeline (https://seagle0128.github.io/doom-modeline/)
(use-package! doom-modeline
              :after
              nerd-icons
              :init
              (setopt
               nerd-icons-font-family "FiraCode Nerd Font"
               doom-modeline-major-mode-icon t
               doom-modeline-major-mode-color-icon t
               doom-modeline-unicode-fallback nil)
              :config
              (doom-modeline-mode 1))

;; Emulate A Terminal (https://codeberg.org/akib/emacs-eat) for Windows only
;; Apply its fork patched for Windows
(when (eq system-type 'windows-nt)
  (use-package! eat
                :straight (:host codeberg
                                 :repo "thearcticcat/emacs-eat"
                                 :branch "windows-hack"
                                 :files ("*.el" ("term" "term/*.el") "*.texi"
                                         "*.ti" ("terminfo/e" "terminfo/e/*")
                                         ("terminfo/65" "terminfo/65/*")
                                         ("integration" "integration/*")
                                         (:exclude ".dir-locals.el" "*-tests.el")))
                :config
                (setq explicit-shell-file-name
                      (or (executable-find "pwsh")
                          (executable-find "powershell")))
                (setq explicit-pwsh-args '("-NoLogo"))))

;; Emacs Polyglot (https://github.com/joaotavora/eglot)
(use-package! eglot
              :hook ((c-ts-mode . eglot-ensure)
                     (c++-ts-mode . eglot-ensure)
                     ;; Format on save using the standard eglot function
                     ((c-ts-mode c++-ts-mode) . (lambda ()
                                                  (add-hook 'before-save-hook #'eglot-format-buffer nil t))))
              :bind (:map eglot-mode-map
                          ("C-c f" . eglot-format-buffer))
              :config
              (setopt eglot-send-changes-idle-time 0.5)

              ;; Customize clangd arguments (like adding -j=4)
              ;; (add-to-list 'eglot-server-programs
              ;;              '((c-ts-mode c++-ts-mode) . ("clangd" "--header-insertion=never")))
              )

;; Format-all (https://github.com/lassik/emacs-format-all-the-code)
(use-package! format-all
              :commands format-all-mode
              :hook ((json-ts-mode nix-mode yaml-ts-mode) . format-all-mode)
              :config
              (setopt format-all-formatters
                      '(("CMake" cmake-format)
                        ("JSON" prettier)
                        ("Nix" alejandra)
                        ("YAML" prettier))))

;; General (https://github.com/noctuid/general.el)
;; (use-package general)

;; Ivy (https://github.com/abo-abo/swiper)
(use-package! ivy
              :init
              (setopt
               ivy-use-virtual-buffers t
               enable-recursive-minibuffers t)
              :bind
              ("C-c C-r" . #'ivy-resume)
              :config
              (ivy-mode 1))

;; Ivy rich (https://github.com/Yevgnen/ivy-rich)
(use-package! ivy-rich
              :after ivy
              :config (ivy-rich-mode 1))

(use-package! just-mode
              :init (setopt just-indent-offset 2))

;; Magit (https://magit.vc/)
(use-package! magit)

;; Markdown Mode for Emacs (https://jblevins.org/projects/markdown-mode/)
(use-package! markdown-mode)

;; A library for Nerd Font icons (https://github.com/rainstormstudio/nerd-icons.el)
(use-package! nerd-icons)

;; Nix mode (https://github.com/NixOS/nix-mode)
(use-package! nix-mode)

;; Projectile (https://github.com/bbatsov/projectile)
(use-package! projectile
              :bind (:map projectile-mode-map
                          ("s-p" . projectile-command-map)
                          ("C-c p" . projectile-command-map))
              :init
              (projectile-mode +1)
              :config
              ;; This tells Emacs built-in project logic which Eglot uses
              ;; to look at Projectile's project list.
              (defun my/project-root-projectile (dir)
                (let ((root (projectile-project-root dir)))
                  (when root (cons 'transient root))))
              (add-hook 'project-find-functions #'my/project-root-projectile))

;; Solarized themes (https://github.com/bbatsov/solarized-emacs)
(use-package! solarized-theme
              :config
              (load-theme 'solarized-selenized-light t))

;; Swiper (https://github.com/abo-abo/swiper)
(use-package! swiper
              :after ivy
              :bind ("C-s" . #'swiper-isearch))

;; Automatically install and use tree-sitter major modes in Emacs 29+. (https://github.com/renzmann/treesit-auto)
(use-package! treesit-auto
              :custom
              (treesit-auto-install 't)
              :config
              (treesit-auto-add-to-auto-mode-alist 'all)
              (global-treesit-auto-mode)
              :hook
              ;; Disable the indentations generated due to namespace
              (c++-ts-mode . (lambda ()
                               (push '((n-p-gp nil nil "namespace_definition") parent-bol 0)
                                     (alist-get 'cpp treesit-simple-indent-rules)))))

;; Code folding using treesit.el
(use-package! treesit-fold
              :hook (prog-mode . (lambda ()
                                   (treesit-fold-mode)
                                   (treesit-fold-indicators-mode)
                                   (treesit-fold-line-comment-mode)))
              :bind (:map treesit-fold-mode-map
                          ("C-c TAB" . treesit-fold-toggle)
                          ("C-c [" . treesit-fold-open-all)
                          ("C-c ]" . treesit-fold-close-all)))

;; Emacs libvterm integration (https://github.com/akermu/emacs-libvterm) for non-Windows systems
(when (not (eq system-type 'windows-nt))
  (use-package! vterm
                :config
                (define-key vterm-mode-map (kbd "M-q") #'vterm-copy-mode)
                (define-key vterm-copy-mode-map (kbd "M-q") #'vterm-copy-mode)))

;; Which key, included after Emacs 30.
(use-package! which-key
              :init
              (setq which-key-idle-delay 1)
              :config
              (which-key-mode))
