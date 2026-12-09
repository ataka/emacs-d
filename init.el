;;;; Emacs の設定 --- 安宅正之 (Masayuki Ataka)  -*- lexical-binding: t; -*-
;; Since: 1998-09-??
;; Git: 2021-12-28 (Tue)

;;
;; Coding System
;;
;; macOS では utf-8-hfs-unix になります。
;; 明示的に止めたい場合は下記コードを復活させます。
;; (when (equal system-type 'darwin)
;;   (set-file-name-coding-system 'utf-8-unix))

;;
;; Edit Options
;;
(set-frame-parameter nil 'alpha '(100 . 90))
(tool-bar-mode -1)
(column-number-mode t)
(setq visible-bell t)
; バックアップ・ファイル `*~` を作らない
(setq make-backup-files nil)
; 自動保存ファイル `#filename#` を作らない
(setq auto-save-default nil)

;; Column
(setq-default tab-width 4)
(setq-default indent-tabs-mode nil)

;;
;; Key bindings
;;
(global-set-key [home] 'beginning-of-buffer)
(global-set-key [end]  'end-of-buffer)
(global-unset-key "\C-z")
(global-unset-key "\C-x\C-z")
(global-unset-key (kbd "s-h")) ; Unset ns-do-hide-emacs
(global-unset-key (kbd "s-H")) ; Unset ns-do-hide-others
(global-unset-key (kbd "s-p")) ; Unset ns-print-buffer

;; 2nd Home Row Mods -- HYPER and SUPER
;;
;; ⌃ : Control (Ctrl, Ctl, C)
;; M : Meta (Met)
;; ⇧ : Shift (Sft)
;; ⌘ : Command (Cmd)
;; s : Super (Sup)
;; H : Hyper (Hyp)
;; A : Alternate (Alt)
;;
;;     ⇧-H                          ⇧-H
;; ⌘-M Hyp Sup Alt Ctl  Ctl Alt Sup Hyp ⌘-M
;; Cmd Sft Met Ctl          Ctl Met Sft Cmd
(when (boundp 'ns-right-option-modifier)
  (setq ns-right-command-modifier 'alt)
  (setq ns-right-option-modifier 'hyper)
  (setq ns-right-control-modifier 'super)

  ;; Hyper
  (global-set-key (kbd "H-o") 'other-window) ; C-x o
  (global-set-key (kbd "H-O") 'other-window-backward) ; C-x O
  (when (fboundp 'rotate-windows) ; Introduced in Emacs 31
    (global-set-key (kbd "H-r") 'rotate-windows)      ; C-x w o ->
    (global-set-key (kbd "H-R") 'rotate-windows-back) ; C-x w o <-
  )
  ;; Super
  (when (fboundp 'window-layout-rotate-clockwise) ; Introduced in Emacs 31
    (global-set-key (kbd "s-r") 'window-layout-rotate-clockwise)     ; C-x w r <-
    (global-set-key (kbd "s-R") 'window-layout-rotate-anticlockwise) ; C-x w r ->
  )
  ;; Alt
)

;; C-h prefix
(define-key help-map "/" 'ispell-complete-word)

;; C-c prefix
(define-key mode-specific-map "c" 'compile)
(define-key mode-specific-map "f" 'find-dired)
(define-key mode-specific-map "g" 'grep)
(define-key mode-specific-map "i" 'imenu-list)
(define-key mode-specific-map "o" 'occur)
(define-key mode-specific-map "r" 'revert-buffer)
(define-key mode-specific-map "u" 'browse-url-at-point)
(define-key mode-specific-map "U" 'quickurl-browse-url-ask)

;;
;; abbrev & skeleton
;;
(setq abbrev-file-name "~/.emacs.d/abbrev.defs")
(quietly-read-abbrev-file)

;; (define-abbrev nxml-mode-abbrev-table "4" "" 'nxml-skeleton-h4)
;; (define-abbrev nxml-mode-abbrev-table "5" "" 'nxml-skeleton-h5)
;; (define-abbrev nxml-mode-abbrev-table "p" "" 'nxml-skeleton-pre)
;; (define-abbrev nxml-mode-abbrev-table "k" "" 'nxml-skeleton-kbd)
;; (define-abbrev nxml-mode-abbrev-table "s" "" 'nxml-skeleton-samp)
;; (define-abbrev nxml-mode-abbrev-table "c" "" 'nxml-skeleton-code)
;; (define-abbrev nxml-mode-abbrev-table "l" "" 'nxml-skeleton-li)
;; (define-abbrev nxml-mode-abbrev-table "u" "" 'nxml-skeleton-ul)
;; (define-abbrev nxml-mode-abbrev-table "o" "" 'nxml-skeleton-ol)

(define-skeleton nxml-skeleton-h4 "h4 element" nil
  "<h4>"  _  "</h4>\n")
(define-skeleton nxml-skeleton-h5 "h5 element" nil
  "<h5>"  _  "</h5>\n")
(define-skeleton nxml-skeleton-pre "pre element" nil
  "<pre class=\"sample\">" _ "</pre>\n")
(define-skeleton nxml-skeleton-kbd "kbd element" nil
  "<kbd>"  _  "</kbd>")
(define-skeleton nxml-skeleton-samp "samp element" nil
  "<samp>"  _  "</samp>")
(define-skeleton nxml-skeleton-code "code element" nil
  "<code>"  _  "</code>")
(define-skeleton nxml-skeleton-li "li element" nil
  > "<li>"  _  "</li>\n")
(define-skeleton nxml-skeleton-ul "ul element" nil
  "<ul>\n"
  > "<li>"_"</li>\n"
  "</ul>")
(define-skeleton nxml-skeleton-ol "ol element" nil
  "<ol>\n"
  > "<li>"_"</li>\n"
  "</ol>")

(define-skeleton gmf-skeleton-task "task ticket" nil
  "# 概要\n" _ "\n"
  "# 対象箇所\n\n"
  "# 作業内容\n\n"
  "# Done定義\n"
)

(define-skeleton gmf-skeleton-bug "bug ticket" nil
  "# 現象\n" _ "\n"
  "# 再現手順\n\n"
  "# 発生端末\n"
  "- 端末名: \n"
  "- OS: \n"
  "- アプリバージョン: \n\n"
  "# 対応方針\n\n"
  "# Done定義\n\n"
)


;;
;; Leaf
;;

;; this enables this running method
;;   emacs -q -l ~/.debug.emacs.d/{{pkg}}/init.el
(eval-and-compile
  (when (or load-file-name byte-compile-current-file)
    (setq user-emacs-directory
          (expand-file-name
           (file-name-directory (or load-file-name byte-compile-current-file))))))

(eval-and-compile
  (customize-set-variable
   'package-archives '(("org"   . "https://orgmode.org/elpa/")
                       ("melpa" . "https://melpa.org/packages/")
                       ("gnu"   . "https://elpa.gnu.org/packages/")
                       ("nongnu" . "https://elpa.nongnu.org/nongnu/")))
  (package-initialize)
  (unless (package-installed-p 'leaf)
    (package-refresh-contents)
    (package-install 'leaf))

  (leaf leaf-keywords
    :ensure t
    :init
    ;; optional packages if you want to use :hydra, :el-get, :blackout,,,
    (leaf hydra :ensure t)
    (leaf el-get :ensure t)
    (leaf blackout :ensure t)

    :config
    ;; initialize leaf-keywords.el
    (leaf-keywords-init))
  )

(leaf leaf
  :config
  (leaf leaf-tree
    :ensure t))

;;
;; Emacs custom settings
;;

(leaf emacs
  :doc "Emacs の自分用設定を書く。パッケージ名の emacs はダミー"
  :bind
  (:mode-specific-map
   ("t" . my/insert-current-time))
  :config
  (defun my/insert-current-time ()
    "Insert current time at point."
    (interactive)
    (insert (format-time-string "%H:%M"))))

;;
;; Pre-installed Packages
;;

(leaf ansi-color
  :hook (compilation-filter . ansi-color-compilation-filter)) ; *Compilation* バッファーで ANSI Color に色を付ける。

(leaf autorevert
  :custom
  (auto-revert-mode-text . " ρ"))

(leaf calendar
  :config
  ;; https://emacs.stackexchange.com/questions/42529/insert-date-using-a-calendar
  (defun calendar-insert-date ()
    "Capture the date at point, exit the Calendar, insert the date."
    (interactive)
    (seq-let (month day year) (save-match-data (calendar-cursor-to-date))
      (calendar-exit)
      (insert (format "[[%d-%02d-%02d]]" year month day))))
  :defer-config
  (define-key calendar-mode-map (kbd "RET") 'calendar-insert-date)
)

(leaf completion-preview
  :emacs>= 30.1
  :custom
  (completion-preview-minimum-symbol-length . 2)
  ; copilot.el の候補と競合するので利用を控えます
  ; :config
  ; (global-completion-preview-mode 1)
)

(leaf cus-edit
  :custom
  `(custom-file . ,(expand-file-name "custom.el" user-emacs-directory))
  :config
  (unless (file-exists-p custom-file)
    (make-empty-file custom-file))
  (load custom-file))

(leaf dired
  :custom
  ;; -l : 必須オプション; 詳細情報を表示する
  ;; -a : 隠しファイルも表示する
  ;; -h : ファイルサイズを K,M を使って表示する
  ;; -g : オーナー情報を表示しない
  ;; -o : グループ情報を表示しない
  (dired-listing-switches . `(,@(if (executable-find "gls") "-lgo --almost-all --group-directories-first --human-readable --time-style=long-iso" "-lahgo")))
  (dired-mouse-drag-files . t))

(leaf editorconfig
  :config
  (editorconfig-mode 1))

(leaf ediff
  :config
  (setq ediff-window-setup-function #'ediff-setup-windows-plain))

(leaf eglot
  :doc
  "M-, 元の場所へ戻る
   M-. 定義元へジャンプする
   M-? 参照元へジャンプする
   M-x eglot-rename リネーム"
  :config
  ;; Bash
  ;;
  ;; $ brew install bash-language-server
  (add-hook 'sh-mode-hook 'eglot-ensure)
  (add-hook 'bash-ts-mode-hook 'eglot-ensure)

  ;; Lua
  ;;
  ;; $ brew install lua-language-server
  (add-hook 'lua-ts-mode-hook #'eglot-ensure)

  ;; Ruby
  ;;
  ;; # Solargraph
  ;;
  ;; $ gem install solargraph
  ;;
  ;; ## Gemfile を使う場合
  ;;
  ;; Gemfile.local で solargraph と yard をインストールする
  ;; ```ruby
  ;; eval_gemfile "Gemfile"
  ;; gem 'solargraph'
  ;; ```
  ;;
  ;; bundle install して、yard を使ってドキュメントを生成する
  ;; ```
  ;; BUNDLE_GEMFILE=Gemfile.local bundle install
  ;; BUNDLE_GEMFILE=Gemfile.local bundle exec yard gems
  ;; ```
  ;;
  ;; Emacs で BUNDLE_GEMFILE を設定する
  ;; ```
  ;; (setenv "BUNDLE_GEMFILE" (expand-file-name "Gemfile.local" "~/project/YOUR_PROJECT"))
  ;; ```
  ;;
  ;; .dir-locals.el に次の一行を入れる
  ;; ```ruby
  ;; ((ruby-base-mode . ((eglot-server-programs . ((ruby-base-mode "bundle" "exec" "solargraph" "socket" "--port" :autoport))))))
  ;; ```
  ;;
  ;; # Ruby-LSP
  ;;
  ;; $ gem install ruby-lsp
  ;;
  ;; Ruby-LSP と Eglot の組み合わせで動かすことができませんでした。
  ;; 解決策が分かったら書きます。

  (add-hook 'ruby-mode-hook 'eglot-ensure)
  (add-hook 'ruby-ts-mode-hook 'eglot-ensure)

  (defun my-set-bundle-gemfile ()
    (interactive)
    (setenv "BUNDLE_GEMFILE" (expand-file-name "Gemfile.local" ".")))

  ;; Swift
  (add-hook 'swift-mode-hook #'eglot-ensure)

  ;; TypeScript
  ;;
  ;; $ npm install -g typescript-language-server typescript
  (add-hook 'typescript-mode-hook 'eglot-ensure)

  :defer-config
  (add-to-list 'eglot-server-programs '(swift-mode . ("sourcekit-lsp")))
)

(leaf image
  :custom
  ;;  (image-auto-resize . 'fit-width)
  (image-auto-resize . t)
)

(leaf jiraid
  :when (file-exists-p "~/project/jiraid")
  :load-path `,(expand-file-name "jiraid" "~/project")
  :commands jiraid-add-overlay-buffer
  :bind
  ("C-c j" . jiraid-add-overlay-buffer)
  :config

  (when (file-exists-p (expand-file-name "jiraid-config.el" user-emacs-directory))
    (load-file (expand-file-name "jiraid-config.el" user-emacs-directory)))

  (setq jiraid-overlay-function
        (lambda (id title)
          (if (assoc-string id (logseq--page-names))
              (format "* %s" title)
            (format "  %s" title))))
)

(leaf lua-ts-mode
  :mode "\\.lua\\'"
  :custom
  (lua-ts-indent-offset . 2)
)

(leaf nxml
  :bind (("C-c C-e" . my-nxml-insert-tag)
         ("C-c C-p" . my-nxml-insert-paragraph))
  :init
  (defun my-nxml-insert-tag ()
    (interactive)
    (insert "<")
    (call-interactively 'nxml-complete)
    (nxml-balanced-close-start-tag-inline))
  (defun my-nxml-insert-paragraph ()
    (interactive)
    (insert "<p")
    (call-interactively 'nxml-balanced-close-start-tag-inline))
  )

(leaf org
  :custom
  (org-babel-do-load-languages . '((emacs-lisp . t)
                                   (shell . t)))
)

(leaf outline
  :custom
  (outline-minor-mode-cycle . t))

(leaf ox-md
  :after org
  :require t)

(leaf ruby-mode
  :custom
  (ruby-align-chained-calls . t)
)

(leaf tab-bar
  :doc "タブバーを表示する

- C-TAB : 次のタブへ移動する
- C-S-TAB : 前のタブへ移動する
- C-u ARG M-x tab-bar-move-to : タブを ARG へ動かす"
  :custom-face
  (tab-bar-tab                . '((t (:foreground "black"   :background "white" :box nil))))
  (tab-bar-tab-inactive       . '((t (:foreground "#4c4f69" :background "#ccd0da")))) ; Catppuccin.Latte.{text, surface0}
  (tab-bar-tab-group-current  . '((t (:foreground "white"   :background "#fe640b" :box nil)))) ; Catppuccin.Latte.peach
  (tab-bar-tab-group-inactive . '((t (:foreground "white" :background "#1e66f5")))) ; Catppuccin.Latte.blue
  :custom
  (tab-bar-new-button-show . nil)
  (tab-bar-close-button-show . nil)
  (tab-bar-format . '(tab-bar-format-history tab-bar-format-tabs-groups tab-bar-separator tab-bar-format-add-tab))
  :config

  (defun tab-bar-tab-group-format-fefault (tab _i $optional current-p)
    (propertize
     (concat (funcall tab-bar-tab-group-function tab)h)
     'face (if current-p 'tab-bar-tab-group-current 'tab-bar-tab-group-inactive)))

  ;; Copied from https://www.rahuljuliato.com/posts/emacs-tab-bar-groups
  (defun my/tab-switch-to-group ()
    "Prompt for a tab group and switch to its first tab.
Uses position instead of index field."
    (interactive)
    (let* ((tabs (funcall tab-bar-tabs-function)))
	  (let* ((groups (delete-dups (mapcar (lambda (tab)
										    (funcall tab-bar-tab-group-function tab))
										  tabs)))
		     (group (completing-read "Switch to group: " groups nil t)))
	    (let ((i 1) (found nil))
		  (dolist (tab tabs)
		    (let ((tab-group (funcall tab-bar-tab-group-function tab)))
			  (when (and (not found)
					     (string= tab-group group))
			  (setq found t)
			  (tab-bar-select-tab i)))
		  (setq i (1+ i)))))))

  (global-set-key (kbd "C-x t g") #'my/tab-switch-to-group)
)

(leaf text-mode
  :custom
  ;; ispell を補完候補に入れない / KMonad と相性が良くないようなのです
  (text-mode-ispell-word-completion . nil)
)

(leaf pixel-scroll
  ;; スクロールを滑らかにする NEW in 29.1
  :init
  (when (fboundp 'pixel-scroll-precision-mode)
    (pixel-scroll-precision-mode t))
)

(leaf toml-ts-mode
  :mode "\\.toml\\'")

(leaf view-mode
  :config
  (add-hook 'find-file-hook
            (lambda ()
              (when (string-match "\\.gz\\'" buffer-file-name)
                (view-mode 1))))
)

(leaf window
  :custom
  ;; ウィンドウが左右分割されるのを抑制する NEW in 23.1
  (split-width-threshold . nil))

(leaf which-key
  :emacs>= 30.1
  :config
  (which-key-mode 1))

(leaf whitestpace
  ; 行頭のスペースだけ目立たせることは出来ない?
  :custom ((whitespace-style . '(face
                                 tabs
                                 spaces ; 空白を表示する
                                 trailing
                                 ; lines  ; 一行が長すぎる時に警告を出さない
                                 space-before-tab
                                 newline
                                 empty
                                 space-after-tab ; tab-width 分のスペースがあったら警告を出す
                                 ; space-mark ; 空白マークを表示しない
                                 tab-mark
                                 ; newline-mark ; 改行マークを表示しない
                                 missing-newline-at-eof
                                 ))
           (whitespace-space-regexp . "^\t*\\( +\\)")
))

(leaf yaml-ts-mode
  :mode ("\\.ya?ml\\'" . yaml-ts-mode))

;;
;; Personal Packages
;;
(leaf logseq
  :when (file-exists-p "~/project/logseq")
  :load-path `,(expand-file-name "logseq" "~/project")
  :commands logseq-markdown-mode
  :config

  ;; Logseq Token
  (require 'auth-source)
  (setq logseq-token (auth-source-pick-first-password :host "logseq.com"))

  (setq logseq-current-graph (expand-file-name "chatwork" logseq-directory))

  ;; Font setting
  (set-face-attribute 'markdown-header-face nil
                      :inherit font-lock-function-name-face
                      :font "fontset-my_header"
                      :fontset "fontset-my_header"
                      :weight 'bold)
  (set-face-attribute 'markdown-link-face nil
                      :underline nil)

  (defun logseq-markdown-tab-command ()
    "Try to expand a YASnippet snippet, otherwise indent block."
    (interactive)
    (unless (and (bound-and-true-p yas-minor-mode)
                 (let ((yas-fallback-behavior 'return-nil))
                   (yas-expand)))
      (logseq-markdown-indent-block)))

  (defun my/logseq-mark-section ()
    (interactive)
    (let ((section-regexp "^\t- ## ")
          start end)
      (save-excursion
        (progn
          (re-search-backward section-regexp nil t)
          (forward-line)
          (setq start (point)))
        (progn
          (or (re-search-forward (concat "^- \\|" section-regexp) nil t)
              (goto-char (point-max)))
          (beginning-of-line)
          (forward-char -1)
          (setq end (point))))
      (push-mark start nil t)
      (goto-char end)))

  (add-hook 'logseq-markdown-mode-hook
            (lambda ()
              (let ((map (make-sparse-keymap)))
                (define-key map (kbd "<tab>") #'logseq-markdown-tab-command)
                (define-key map (kbd "<S-tab>") #'logseq-markdown-outdent-block)
                (push (cons 'outline-minor-mode map)
                      minor-mode-overriding-map-alist))))

  (add-hook 'logseq-markdown-mode-hook
            (lambda ()
              ;; (whitespace-mode 1)
              (indent-bars-mode 1)
              (outline-minor-mode 1)
              (auto-revert-mode 1)
              (setq markdown-header-scaling t)
              (setq markdown-fontify-code-blocks-natively t)
              (setq markdown-hide-urls t) ; C-c C-x C-l for markdown-toggle-url-hiding
              ))
)

;;
;; Post-installed Packages
;;

(leaf adoc-mode
  :ensure t)

(leaf agent-shell
  :doc "Emacs 内から Agent Client Protocol を通じて各種 LLM にアクセスする"
  :ensure t
)

(leaf atomic-chrome
  :doc "GhostText と併用してブラウザーのテキストエリアの編集を Emacs から行なう

- ウェブブラウザー上で `Cmd + Shift + k` すると開始。
- `C-c C-c`: 終了"
  :ensure t
  :config
  (atomic-chrome-start-server)
  :custom
  (atomic-chrome-url-major-mode-alist . '(("github\\.com" . gfm-mode)
                                          ("chatwork\\.com" . chatwork-mode))))

(leaf blamer
  :doc "Git Blame をカレントラインに表示する

- `M-x blamer-show-commit-info`: commit info を表示する
- `M-x blamer-show-posframe-commit-info`: commit info を posframe で表示する"
  :ensure t
  :bind
  (:mode-specific-map
   ("b" . blamer-show-commit-info))
  :global-minor-mode global-blamer-mode
  :custom
  (blamer-max-commit-message-length . 80) ; 30
  (blamer-idle-time . 4.0)
)

(leaf chatgpt-shell
  :doc "Multi LLM クライアント"
  :ensure t
  :custom
  (chatgpt-shell-perplexity-key . (lambda () (auth-source-pick-first-password :host "api.perplexity.com"))))

(leaf clmemo
  :ensure t
  :bind (("C-x M" . clmemo))
  :custom ((add-log-mailing-address . "masayuki.ataka@gmail.com")
           (add-log-full-name . "Masayuki Ataka")
           (clmemo-file-name . "~/Documents/cwbinder/cwmemo/clmemo.txt")
           (clmemo-time-string-with-weekday . t))
  :config
  (leaf blgrep
    :ensure t
    :custom ((blgrep-buffer-name-alias-alist . '(("clmemo" . "~/Documents/cwbinder/cwmemo/clmemo.txt")))))
)

(leaf clojure-mode
  :ensure t
  :hook (clojure-mode-hook . eglot-ensure)
)

(leaf claude-code-ide
  :vc (:url "https://github.com/manzaltu/claude-code-ide.el" :rev :newest)
  :bind
  ("C-c C-'" . claude-code-ide-menu)
  :custom
  (claude-code-ide-terminal-backend . 'vterm)
  :config
  (claude-code-ide-emacs-tools-setup)

  (defun my/vterm-copy-mode-cursor-fix ()
    "コピーモードでカーソルを表示する"
    (if vterm-copy-mode
        (setq-local cursor-type 'box)
      (setq-local cursor-type nil)))

  (add-hook 'vterm-copy-mode-hook #'my/vterm-copy-mode-cursor-fix)
)

(leaf consult
  :ensure t
  :bind
  ("C-c b" . consult-buffer)
)

(leaf copilot
  :doc "GitHub Copilot の補完機能を使う"
  :ensure t
  :bind (:copilot-completion-map
         ("C-e" . copilot-accept-completion)
         ("M-n" . copilot-next-completion)
         ("M-p" . copilot-previous-completion)))

(leaf copilot-chat
  :doc "GitHub Copilot のチャット機能を使う"
  :ensure t
  :custom
  (copilot-chat-frontend . 'markdown))

(leaf corfu
  :ensure t
  :init
  (global-corfu-mode 1)
  (corfu-popupinfo-mode 1)              ; 補完入力に対して補助ドキュメントをポップアップ表示する
  :bind
  ("SPC" . corfu-insert-separator)
  :custom
  (corfu-auto . t)
  (corfu-auto-prefix . 2)
  (corfu-cycle . t)
  (corfu-on-exact-match . nil)
  (corfu-popupinfo-delay . '(1.0 . 0.5))
  ;; Emacs 30 以降; Ispell の補完関数を無効化
  (text-mode-ispell-word-completion . nil)

  :config
  ;; macOS で child frame を閉じる際にフォーカスが別アプリに移る問題のワークアラウンド
  ;; ref. https://github.com/d12frosted/homebrew-emacs-plus/issues/119
  (advice-add 'corfu-quit :after
              (lambda (&rest _)
                (when (frame-live-p (selected-frame))
                  (x-focus-frame (selected-frame)))))
)

(leaf diredfl
  :doc "Dired に Font-Lock で色を付ける"
  :ensure t
  :custom-face
  (diredfl-dir-name    . '((t (:foreground "#1e66f5" :background nil)))) ; catppuccin.latte.blue
  (diredfl-file-name   . '((t (:foreground "#4c4f69" :background nil)))) ; catppuccin.latte.text
  (diredfl-file-suffix . '((t (:foreground "#9ca0b0" :background nil)))) ; catppuccin.latte.overlay0
  (diredfl-dir-priv    . '((t (:foreground "#1e66f5" :background nil)))) ; catppuccin.latte.blue
  (diredfl-read-priv   . '((t (:foreground "#df8e1d" :background nil)))) ; catppuccin.latte.yellow
  (diredfl-write-priv  . '((t (:foreground "#d20f39" :background nil)))) ; catppuccin.latte.red
  (diredfl-exec-priv   . '((t (:foreground "#40a02b" :background nil)))) ; catppuccin.latte.green
  (diredfl-no-priv     . '((t (:foreground "#6c6f85" :background nil)))) ; catppuccin.latte.subtext0
  :config
  (diredfl-global-mode))

(leaf dired-preview
  :doc "M-x dired-preview-mode でプレビューを表示する"
  :ensure t)

(leaf edit-indirect
  :ensure t)

(leaf eat
  :ensure t)

(leaf fcopy
  :ensure t
  :bind (("C-c k" . fcopy)))

(leaf forge
  :doc "Magit で Pull Request を扱う。利用前に M-x forge-pull が必要です。"
  :ensure t
  :after magit)

(leaf git-gutter
  :doc "Git の変更差分を Fringe に表示する"
  :ensure t
  :bind
  (:goto-map
   ("h" . git-gutter:next-hunk)
   ("H" . git-gutter:previous-hunk))
  :custom-face
  (git-gutter:added    . '((t (:background "#40a02b")))) ; catppuccin.latte.green
  (git-gutter:deleted  . '((t (:background "#d20f39")))) ; catppuccin.latte.red
  (git-gutter:modified . '((t (:background "#df8e1d")))) ; catppuccin.latte.yellow
  :global-minor-mode global-git-gutter-mode
)

(leaf git-link
  :doc "GitHub/BitBucket/GitLab URL を取得する"
  :ensure t)

(leaf gnuplot
  :ensure t
  :mode ("\\.plt\\'" . gnuplot-mode))

(leaf graphviz-dot-mode
  :ensure t
  :custom
  (graphviz-dot-indent-width . 2))

(leaf imenu-list
  :ensure t
  :custom ((imenu-list-size . 0.3)
           (imenu-list-position . 'right)
           (imenu-list-auto-resize . nil)))

(leaf indent-bars
  :ensure t
  :custom
  (indent-bars-width-frac . 0.1)) ; default 0.25

(leaf jira
  :doc "JIRA 用のパッケージ

https://github.com/unmonoqueteclea/jira.el
v0.2.2 を試すも動かず... 何か設定を間違えているのかしらん?
"
  :ensure t
  :custom
  `(jira-base-url . ,(getenv "JIRA_BASE_URL"))
  (jira-api-version . 3)
  :config
  (require 'auth-source)
  (setq jira-username (car (auth-source-user-and-password "jira.com"))
        jira-token    (auth-source-pick-first-password :host "jira.com"))
)

(leaf just-ts-mode
  :mode ("[Jj]ustfile\\'" . just-ts-mode)
  :ensure t)

(leaf kbd-mode
  :doc "KMonad の設定ファイル *.kbd の編集用メジャーモード"
  :vc (:url "https://github.com/kmonad/kbd-mode"))

(leaf magit
  :ensure t
  :bind (("C-c v" . magit-status))
  :config
  (defun my/magit-log-head-other-window ()
    (interactive)
    (let ((win (selected-window)))
      (other-window 1)
      (split-window-below)
      (magit-log-head)
      (select-window win)))
)

(leaf magit-delta
  :doc "magit-delta は line-numbers や side-by-side と (まだ) 一緒には動かないのでケアが必要です
  ref. https://github.com/dandavison/magit-delta/issues/13

  `:custom` 実行のタイミングでは `xterm-color--support-truecolor` が定義されておらずエラーになるので、`:config` で設定しています。"
  :ensure t
  :when (executable-find "delta")
  :after magit
  :hook (magit-mode-hook . magit-delta-mode)
  :config
  (setq magit-delta-delta-args `("--max-line-distance" "0.6"
                                 "--true-color" ,(if xterm-color--support-truecolor "always" "never")
                                 "--color-only"
                                 "--features" "magit-delta")))

(leaf marginalia
  :ensure t
  :init (marginalia-mode 1))

(leaf markdown-mode
  :ensure t
  :mode ("\\.md\\'" . gfm-mode)
  :custom
  (markdown-command . `("pandoc"
                        ,(concat "--from=markdown"
                                 "-auto_identifiers"
                                 "-hard_line_breaks"
                                 "+yaml_metadata_block")
                        "--to=html5"
                        "--no-highlight"
                        "--preserve-tabs"
                        "--wrap=none"
                        "--shift-heading-level-by=3"
;                        "--standalone"
;                        "--template=mytemplate.html"
                        ))
  (markdown-command-needs-filename . t)
  (markdown-fontify-code-blocks-natively . t)
  (markdown-header-scaling . t)
  :config
  ;; Font setting
  (set-face-attribute 'markdown-header-face nil
                      :inherit font-lock-function-name-face
                      :font "fontset-my_header"
                      :fontset "fontset-my_header"
                      :weight 'bold)
  (set-face-attribute 'markdown-link-face nil
                      :underline nil)
)

(leaf mermaid-mode
  :doc "mmdc コマンドをインストールするために

  npm install -g @mermaid-js/mermaid-cli

  brew の提供は no longer supported"
  :ensure t
  :mode "\\.mmdc\\'")

(leaf nerd-icons-corfu
  :ensure t
  :after corfu
  :config
  (add-to-list 'corfu-margin-formatters #'nerd-icons-corfu-formatter))

(leaf nerd-icons-completion
  :ensure t
  :after marginalia
  :config
  (nerd-icons-completion-mode)
  (add-hook 'marginalia-mode-hook #'nerd-icons-completion-marginalia-setup))

(leaf nerd-icons-dired
  :ensure t
  :config
  (add-hook 'dired-mode-hook #'nerd-icons-dired-mode))

(leaf nushell-ts-mode
  :ensure t
  :mode ("\\.nu\\'" . nushell-ts-mode))

(leaf orderless
  :ensure t
  :custom ((completion-styles . '(orderless basic))
           (completion-category-defaults . nil)
           (completion-category-overrides . '((file (styles partial-completion)))))
  :config
  (setq completion-ignore-case t)
  (with-eval-after-load 'corfu
      (add-hook 'corfu-mode-hook
                (lambda ()
                  (setq-local orderless-matching-styles '(orderless-flex)))))
)

(leaf plantuml-mode
  :ensure t
  :custom
  (plantuml-indent-level . 2)
  (plantuml-executable-args . '("-headless" "-Pteoz=true"))
  (plantuml-executable-path . "/opt/homebrew/bin/plantuml")
  (plantuml-default-exec-mode . 'executable)
  (plantuml-output-type . "png")
)

(leaf protobuf-ts-mode
  :ensure t)

(leaf projectile
  :ensure t
  :init (projectile-mode +1)
  :bind (("C-c p" . projectile-command-map)))

(leaf rainbow-delimiters
  :ensure t
  :hook
  (prog-mode-hook . rainbow-delimiters-mode))

(leaf rainbow-mode
  "カラーコードを背景色で表示する"
  :ensure t
  :hook
  (emacs-lisp-mode-hook . rainbow-mode)
  (org-mode-hook . rainbow-mode)
  (toml-ts-mode-hook . rainbow-mode))

(leaf ripgrep
  :ensure t)

(leaf show-font
  :ensure t)

(leaf swift-mode
  :ensure t)

(leaf typescript-mode
  :ensure t
  :mode "\\.ts\\'")

(leaf textile-mode
  :ensure t
  :mode "\\.textile\\'")

(leaf vertico
  :ensure t
  :init (vertico-mode 1)
  :custom ((vertico-cycle . t)))

(leaf vterm
  :ensure t
  :config

  (defun my/toggle-vterm ()
    "Toggle vterm terminal."
    (interactive)
    (let* ((vterm-buffer (get-buffer "*vterm*"))
           (vterm-window (get-buffer-window "*vterm*"))
           (current-project-root (or (and (project-current)
                                          (project-root (project-current)))
                                     default-directory))
           (vterm-dir (when vterm-buffer
                        (with-current-buffer vterm-buffer
                          default-directory))))
      (if (and vterm-window (eq (selected-window) vterm-window))
          (quit-window)
        (let* ((default-directory current-project-root)
               (vterm-buf (vterm)))
          (with-current-buffer vterm-buf))
;          (evil-insert-state))
        ;; 現在バッファのプロジェクトが異なるなら、気を利かせてディレクトリ移動する
        (when (and vterm-dir
                   (not (string= (file-truename current-project-root)
                                 (file-truename vterm-dir))))
          (vterm-send-string (format "cd %s" current-project-root))
          (vterm-send-return)
          (with-current-buffer vterm-buffer
            (setq-local default-directory current-project-root))))))
)

(leaf wgrep
  :ensure t)

(leaf yasnippet
  :doc "スニペットを登録・入力する。

- C-c & C-n (M-x yas-new-snippet) で登録
- C-c & C-v (M-x yas-visit-snippet-file) で修正
- M-x yas-insert-snippet で入力
- TAB 文字をそのまま使う場合は `# expand-env: ((yas-indent-line 'fixed))` を入れる"
  :ensure t
  :config
  (yas-global-mode 1))

;;
;; Tree-Sitter settings
;;

(leaf treesit
  :config
  (setq treesit-font-lock-level 4)

  ;; see https://www.masteringemacs.org/article/how-to-get-started-tree-sitter
  ;; 文法定義ファイルのインストールは M-x treesit-install-language-grammer
  ;; list available at https://github.com/tree-sitter/tree-sitter/wiki/List-of-parsers
  (setq treesit-language-source-alist
        '(;; tree-sitter official
          (bash "https://github.com/tree-sitter/tree-sitter-bash")
          (json "https://github.com/tree-sitter/tree-sitter-json")
          (php  "https://github.com/tree-sitter/tree-sitter-php" "master" "php/src")
          (ruby "https://github.com/tree-sitter/tree-sitter-ruby")
          ;; user based
          (mermaid "https://github.com/monaqa/tree-sitter-mermaid")
          (nu   "https://github.com/nushell/tree-sitter-nu")
          (lua  "https://github.com/tree-sitter-grammars/tree-sitter-lua")
          (proto "https://github.com/mitchellh/tree-sitter-proto")
          (toml "https://github.com/tree-sitter-grammars/tree-sitter-toml")
          (yaml "https://github.com/tree-sitter-grammars/tree-sitter-yaml")
          (just "https://github.com/IndianBoy42/tree-sitter-just")
        ))

  ;;
  ;; Remap major mode

  ;; Bash
  (when (treesit-language-available-p 'bash)
    (setq major-mode-remap-alist (cons '(sh-mode . bash-ts-mode) major-mode-remap-alist))
    (setq sh-basic-offset 2))

  ;; JSON
  (when (treesit-language-available-p 'json)
    (setq major-mode-remap-alist (cons '(json-mode . json-ts-mode) major-mode-remap-alist))
    )

  ;; Ruby
  (when (treesit-language-available-p 'ruby)
    (setq major-mode-remap-alist (cons '(ruby-mode . ruby-ts-mode) major-mode-remap-alist))
    )
)

(leaf treesit-fold
  :doc "Tree-Sitter を使ってコードの folding をサポートする

  実行には各モードで M-x treesit-fold-indicators-mode を実行する"
  :vc ( :url "https://github.com/emacs-tree-sitter/treesit-fold"))


;;
;; packages in ~/project
;;

;;
;; T-Code
;;
;; (let ((tcdir (expand-file-name "~/project/tc")))
;;   (unless (member tcdir load-path)
;;     (setq load-path (append (cons tcdir
;;                                   (seq-filter (lambda (f) (not (string-match "\\.elc?$" f))) (cddr directory-files tcdir t))) load-path))))

(let ((tcdir (expand-file-name "~/project/tc")))
  (unless (member tcdir load-path)
    (setq load-path (cons tcdir load-path))))

(setq tcode-init-file-name "~/.emacs.d/.tc")
(setq eelll-expert nil)
(setq tcode-auto-help 'delete-the-char)

(add-hook 'tcode-ready-hook
	      '(lambda ()
             ;; 	     (if (y-or-n-p "Dvorak keyboard? ")
             ;; 		 (tcode-set-key-layout "dvorak")
             ;; 	       (set-tcode-mode-key "/" nil)
             ;; 	       (setq tcode-input-command-list
             ;; 		     (cons 'nxml-electric-slash tcode-input-command-list)))
	         (tcode-set-key-layout "dvorak")
	         (setq tcode-input-command-list
		           (cons 'org-self-insert-command tcode-input-command-list))
	         (tcode-initialize-input-statistics)
	         (set-tcode-mode-key "\\" 'tcode-insert-ya-outset)
                                        ;	     (set-tcode-mode-key "[" 'tcode-katakana-previous-char)
                                        ;	     (set-tcode-mode-key "]" 'tcode-mazegaki-show-yomi-region))

             (defun my/tcode-on ()
               "MacTcode をオフにして、Emacs の tcode をオンにする。"
               (interactive)
               (when (executable-find "macism")
                 (call-process "macism" nil nil nil "com.apple.keylayout.ABC"))
               (unless current-input-method
                 (toggle-input-method)))

             (defun my/tcode-off ()
               "MacTcode をオフにして、Emacs の tcode をオフにする。"
               (interactive)
               (when (executable-find "macism")
                 (call-process "macism" nil nil nil "com.apple.keylayout.ABC"))
               (when current-input-method
                 (toggle-input-method)))

             (global-set-key (kbd "<f17>") #'my/tcode-off) ; Opt + Shift + t -> F17
             (global-set-key (kbd "<f18>") #'my/tcode-on)  ; Opt + Shift + n -> F18

             (defun my/tcode-set-cursor-color ()
               (let ((tcode-mode-p tcode-mode)
                     (hl-line-mode-p (and (boundp 'hl-line-mode) hl-line-mode)))
                 (cond
                  ((and tcode-mode-p hl-line-mode-p) (set-cursor-color "#d20f39")) ; catppuccin.latte.red
                  (tcode-mode-p                      (set-cursor-color "#40a02b")) ; catppuccin.latte.green
                  (t                                 (set-cursor-color "black"))))
               )

             (when (executable-find "macism")
               (defun my/macTcode-toggle ()
                 (interactive)
                 (let ((current-source (with-temp-buffer
                                        (call-process "macism" nil t nil)
                                        (string-trim (buffer-string)))))
                   (when (string-equal current-source "jp.mad-p.inputmethod.MacTcode")
                     (call-process "macism" nil nil nil "com.apple.keylayout.ABC"))))
               (add-function :after after-focus-change-function #'my/macTcode-toggle)
             )

             (add-function :after after-focus-change-function #'my/tcode-set-cursor-color)
             (add-hook 'tcode-toggle-hook #'my/tcode-set-cursor-color)
             (add-hook 'minibuffer-mode-hook #'my/tcode-set-cursor-color)
             ;; 下記のコードでは minibuffer 脱出時にカーソルの色が変わりません。理由は不明です。
             ;; (add-hook 'minibuffer-exit-hook #'my/tcode-set-cursor-color)
	         ))

(setq tcode-default-input-method "japanese-TT-Code")
(add-hook 'tcode-after-load-table-hook
	  '(lambda ()
	     (when (memq tcode-input-method '(ttcode))
	       (tcode-set-action-to-table '(24 1) "辰")
	       (tcode-set-action-to-table '(6 19) "刀")
	       (tcode-set-action-to-table '(7 28) "臣")

	       (tcode-set-action-to-table '(14 4) "彡")
	       (tcode-set-action-to-table '(20 4) "广")
	       (tcode-set-action-to-table '(21 4) "厂")
	       (tcode-set-action-to-table '(22 4) "尸")
	       (tcode-set-action-to-table '(23 4) "囗")
	       (tcode-set-action-to-table '(24 4) "匚")
	       (tcode-set-action-to-table '(25 5) "几")
	       (tcode-set-action-to-table '(26 5) "且")
	       (tcode-set-action-to-table '(27 5) "弓")
	       (tcode-set-action-to-table '(28 5) "酉")
	       (tcode-set-action-to-table '(29 5) "其")
	       (tcode-set-action-to-table '(25 7) "舟")
	       (tcode-set-action-to-table '(26 7) "馬")
	       (tcode-set-action-to-table '(27 7) "禾")
	       (tcode-set-action-to-table '(28 7) "貝")
	       (tcode-set-action-to-table '(29 7) "彳")
	       (tcode-set-action-to-table '(25 8) "隹")
	       (tcode-set-action-to-table '(26 8) "頁")
	       (tcode-set-action-to-table '(27 8) "廴")
	       (tcode-set-action-to-table '(28 8) "巾")
	       (tcode-set-action-to-table '(29 8) "扁")
	       (tcode-set-action-to-table '(25 9) "髟")
	       (tcode-set-action-to-table '(26 9) "殳")
	       (tcode-set-action-to-table '(27 9) "攵")
	       (tcode-set-action-to-table '(28 9) "斤")
	       (tcode-set-action-to-table '(29 9) "虍")
	       )))

;; T-Code extended zap to char.
(global-set-key "\M-z" 'tcode-zap-to-char)

;; toggle help
(defun tcode-toggle-delete-char ()
  (interactive)
  (if (eq tcode-auto-help 'delete-the-char)
      (setq tcode-auto-help t)
    (setq tcode-auto-help 'delete-the-char)))

;; Set Shift-space toggle-input-method.
(defun insert-space-and-toggle-input-method ()
  (interactive)
  (unless (or (bolp)
	      (= (preceding-char) ?、)
	      (= (preceding-char) ?。))
    (insert " "))
  (toggle-input-method))

(if (memq window-system '(x w32 mac))
    (global-set-key [?\S- ] 'insert-space-and-toggle-input-method)
  (global-set-key "\C- " 'insert-space-and-toggle-input-method))

;; Set Ctrl-space kkc region.
(setq tcode-kkc-toroku 1)

(defun tcode-kkc-region-with-gud ()
  (interactive)
  (if (tcode-on-p)
      (call-interactively 'tcode-kkc-region)
    (require 'gud)
    (call-interactively 'gud-break)))

(define-key ctl-x-map " " 'tcode-kkc-region-with-gud)
(add-hook 'gdb-mode-hook
	  '(lambda ()
	     (define-key ctl-x-map " " 'tcode-kkc-region-with-gud)))

;;;; Dvorak 対応
;;     (mapcar
;;      (function
;;       (lambda (elm)
;;        (let ((code (car elm))
;; 	     (key (cdr elm)))
;; 	 (set-tcode-mode-key key nil code))))
;;     ;; 対応 (キーアドレス . 実際に入力される文字)
;;     '(( 0 .  ?1) ( 1 . ?2) ( 2 . ?3) ( 3 . ?4) ( 4 . ?5) ; 一段目左
;;       ( 5 .  ?6) ( 6 . ?7) ( 7 . ?8) ( 8 . ?9) ( 9 . ?0) ; 一段目右
;;
;;       (10 .  ?') (11 . ?,) (12 . ?.) (13 . ?p) (14 . ?y) ; 二段目左
;;       (15 .  ?f) (16 . ?g) (17 . ?c) (18 . ?r) (19 . ?l) ; 二段目右
;;
;;       (20 .  ?a) (21 . ?o) (22 . ?e) (23 . ?u) (24 . ?i) ; 三段目左
;;       (25 .  ?d) (26 . ?h) (27 . ?t) (28 . ?n) (29 . ?s) ; 三段目右
;;
;;       (30 . ?\;) (31 . ?q) (32 . ?j) (33 . ?k) (34 . ?x) ; 四段目左
;;       (35 .  ?b) (36 . ?m) (37 . ?w) (38 . ?v) (39 . ?z))) ; 四段目右

;; (setq special-display-buffer-names
;;       '(("*T-Code Help*"
;; 	 (name . "TC Help")
;; 	 (top .  -1)
;; 	 (left . -1)
;; 	 (width . 63)
;; 	 (minibuffer . nil)
;; 	 (menu-bar-lines . nil)
;; 	 (tool-bar-lines . nil)
;; 	 (left-fringe . 0)
;; 	 (right-fringe . 0)
;; 	 (vertical-scroll-bars . right)
;; 	 )))
(require 'tc-setup)

;;
;; Chatwork
;;
(leaf chatwork
  :when (file-exists-p "~/project/chatwork")
  :load-path "~/project/chatwork"
  :commands chatwork chatwork-send-message-in-region chatwork-mode
  :config
  ;; Chatwork Token
  (require 'auth-source)
  (setq chatwork-token (auth-source-pick-first-password :host "chatwork.com"))
)

;;
;; Control Chrome
;;
(when (file-exists-p "~/project/control-chrome/control-chrome.el")
  (load "~/project/control-chrome/control-chrome.el")
  (global-set-key (kbd "C-z C-v") 'control-chrome-scroll-down)
  (global-set-key (kbd "C-z M-v") 'control-chrome-scroll-up)
)

;;
;; Sorted
;;
(when (file-exists-p "~/project/sorted/sorted.el")
  (load "~/project/sorted/sorted.el"))

;;
;; Font Settings
;;
(setq use-default-font-for-symbols nil)

(setq my-font-style 'udev-gothic)
(setq my-font-style 'monolisa)
(setq my-font-style 'monokomachi)
(setq my-font-style 'tsugimono)
;; TTY モードではフォント管理は Emacs ではなくターミナルエミュレーターが行うので、
;; ここでは Graphic モードの設定のみを行います
(when (display-graphic-p)
  (cond
   ((eq my-font-style 'udev-gothic)
    ;; UDEV Gothic NFLG 2.0 is available at https://github.com/yuru7/udev-gothic
    (set-face-attribute 'default nil :family "UDEV Gothic NFLG" :height 120)
    (set-fontset-font t 'unicode (font-spec :family "UDEV Gothic NFLG") nil 'append)

    ;; BIZ UDGothic is installed to macOS by default
    (set-face-attribute 'fixed-pitch nil :family "BIZ UDGothic")

    ;; BIZ UDPGothic is available at https://fonts.google.com/specimen/BIZ+UDPGothic
    (set-face-attribute 'variable-pitch nil :family "BIZ UDPGothic")
    )

   ((eq my-font-style 'monolisa)
    (set-face-attribute 'default nil :family "MonoLisa r1" :height 120)
    (set-fontset-font t 'japanese-jisx0213.2004-1 (font-spec :family "BIZ UDGothic") nil 'append)
    (let ((ja-font (font-spec :family "BIZ UDGothic")))
      (set-fontset-font t #x2025 ja-font) ; ‥
      (set-fontset-font t #x2026 ja-font) ; …
      (set-fontset-font t #x203b ja-font) ; ※
      (set-fontset-font t #x25a0 ja-font) ; ■
      (set-fontset-font t #x25a1 ja-font) ; □
      (set-fontset-font t #x25b2 ja-font) ; ▲
      (set-fontset-font t #x25b3 ja-font) ; △
      (set-fontset-font t #x25bc ja-font) ; ▼
      (set-fontset-font t #x25bd ja-font) ; ▽
      (set-fontset-font t #x25c6 ja-font) ; ◆
      (set-fontset-font t #x25c7 ja-font) ; ◇
      (set-fontset-font t #x25cb ja-font) ; ○
      (set-fontset-font t #x25ce ja-font) ; ◎
      (set-fontset-font t #x25cf ja-font) ; ●
      (set-fontset-font t #x2605 ja-font) ; ★
      (set-fontset-font t #x2606 ja-font) ; ☆
      )
    ;; SF Symbols
    (set-fontset-font t nil "SF Pro Display" nil 'append)
    ;; 変体かな
    (set-fontset-font t nil "Noto Serif Hentaigana" nil 'append)
    ;; check width of font with `(string-pixel-width "a")`
    (add-to-list 'face-font-rescale-alist `("BIZ UDGothic" . ,(/ 150.0 120))) ; 1.25
    (add-to-list 'face-font-rescale-alist `("Noto Serif Hentaigana" . ,(/ 160.0 120))) ; 1.333...3

    (set-face-attribute 'fixed-pitch nil :family "JetBrainsMono Nerd Font Mono")
    (add-to-list 'face-font-rescale-alist `("JetBrainsMono.*" . ,(/ 130.0 120))) ; 1.083...3

    (set-face-attribute 'variable-pitch nil :family "BIZ UDPGothic")

    (nerd-icons-set-font)
    )

   ((eq my-font-style 'monokomachi)
    (set-face-attribute 'default nil :family "MonoKomachi80" :height 120)
    (set-fontset-font t 'japanese-jisx0213.2004-1 (font-spec :family "MonoKomachi80") nil 'append)
;    (let ((ja-font (font-spec :family "MonoKomachi80")))
    (let ((ja-font (font-spec :family "BIZ UDGothic")))
      (set-fontset-font t #x2025 ja-font) ; ‥
      (set-fontset-font t #x2026 ja-font) ; …
      (set-fontset-font t #x203b ja-font) ; ※
      (set-fontset-font t #x25a0 ja-font) ; ■
      (set-fontset-font t #x25a1 ja-font) ; □
      (set-fontset-font t #x25b2 ja-font) ; ▲
      (set-fontset-font t #x25b3 ja-font) ; △
      (set-fontset-font t #x25bc ja-font) ; ▼
      (set-fontset-font t #x25bd ja-font) ; ▽
      (set-fontset-font t #x25c6 ja-font) ; ◆
      (set-fontset-font t #x25c7 ja-font) ; ◇
      (set-fontset-font t #x25cb ja-font) ; ○
      (set-fontset-font t #x25ce ja-font) ; ◎
      (set-fontset-font t #x25cf ja-font) ; ●
      (set-fontset-font t #x2605 ja-font) ; ★
      (set-fontset-font t #x2606 ja-font) ; ☆
      )

    ;; SF Symbols
    (set-fontset-font t nil "SF Pro Display" nil 'append)
    ;; 変体かな
    (set-fontset-font t nil "Noto Serif Hentaigana" nil 'append)
    ;; check width of font with `(string-pixel-width "a")`
    (add-to-list 'face-font-rescale-alist `("Noto Serif Hentaigana" . ,(/ 160.0 120))) ; 1.333...3

    (set-face-attribute 'fixed-pitch nil :family "JetBrainsMono Nerd Font Mono")
    (add-to-list 'face-font-rescale-alist `("JetBrainsMono.*" . ,(/ 130.0 120))) ; 1.083...3

    (set-face-attribute 'variable-pitch nil :family "BIZ UDPGothic")

    (nerd-icons-set-font)
    )

   ;; TsugiMonoCode80: MonoLisaCode r2 と IBM Plex Sans JP を合成し、日本語を平体 80% にしたフォント
   ;; https://github.com/IBM/plex/releases で IBM Plex Sans JP を入手できます
   ((eq my-font-style 'tsugimono)
    (set-face-attribute 'default nil :family "TsugiMonoCode80" :height 120)
    (set-fontset-font t 'japanese-jisx0213.2004-1 (font-spec :family "TsugiMonoCode80") nil 'append)
    ;; Enclosed CJK Letters and Months (囲み CJK 文字・月): ㈱ ㈳ ㈠ ㊤ ㋀ など
    (set-fontset-font t '(#x3200 . #x32ff) (font-spec :family "TsugiMonoCode80"))
    ;; CJK Compatibility (CJK 互換文字): ㍉ ㌔ ㎢ ㏄ など
    (set-fontset-font t '(#x3300 . #x33ff) (font-spec :family "TsugiMonoCode80"))
    ;; 'monokomachi の BIZ UDGothic と同じく、これらの記号は日本語フォントの字形で表示する。
    ;; TsugiMonoCode80 では、これらの記号は MonoLisa の半角の字形になっている。
    ;; ‥ ※ △ ▽ ★ ☆ は MonoLisa にないので、TsugiMonoCode80 ですでに IBM Plex Sans JP の全角になっている。
    ;; IBM Plex Sans JP は行間 (lineGap) が広く、macOS の Emacs は行間を行の高さに足す。
    ;; :minspace t を付けて行間を足さないようにしないと、記号を含む行が高くなる。
    (let ((ja-font (font-spec :family "IBM Plex Sans JP" :minspace t)))
      (set-fontset-font t #x2026 ja-font) ; …
      (set-fontset-font t #x25a0 ja-font) ; ■
      (set-fontset-font t #x25a1 ja-font) ; □
      (set-fontset-font t #x25b2 ja-font) ; ▲
      (set-fontset-font t #x25bc ja-font) ; ▼
      (set-fontset-font t #x25c6 ja-font) ; ◆
      (set-fontset-font t #x25c7 ja-font) ; ◇
      (set-fontset-font t #x25cb ja-font) ; ○
      (set-fontset-font t #x25ce ja-font) ; ◎
      (set-fontset-font t #x25cf ja-font) ; ●
      )
    ;; Checking
    ;; 0123456789|
    ;; こんにちは|
    ;; 你好早晨①|
    ;; ㈱㈳㈠⑴㎢|
    ;; ○×■αд|
    ;; 㔫华𠮷啃遼|
    ;; ttt안녕하세요|

    ;; SF Symbols
    (set-fontset-font t nil "SF Pro Display" nil 'append)
    ;; 変体かな
    (set-fontset-font t nil "Noto Serif Hentaigana" nil 'append)
    ;; check width of font with `(string-pixel-width "a")`
    ;; IBM Plex Sans JP は幅を 1.33 倍にする (ja-font の記号用)
    (add-to-list 'face-font-rescale-alist `("IBM Plex Sans JP" . ,(/ 160.0 120))) ; 1.333...3
    (add-to-list 'face-font-rescale-alist `("Noto Serif Hentaigana" . ,(/ 160.0 120))) ; 1.333...3

    (set-face-attribute 'fixed-pitch nil :family "JetBrainsMono Nerd Font Mono")
    (add-to-list 'face-font-rescale-alist `("JetBrainsMono.*" . ,(/ 130.0 120))) ; 1.083...3

    ;; IBM Plex Sans JP は行間 (lineGap) が広く、tab-bar などの行が高くなるので使わない
    (set-face-attribute 'variable-pitch nil :family "BIZ UDPGothic")

    (nerd-icons-set-font)
    )

   (t
    (message "No font settings")
    )
   )

  ;; Victor Mono is available at https://rubjo.github.io/victor-mono/
  ;; Hiragino Maru Gothic ProN is installed to macOS by default
  (create-fontset-from-ascii-font "VictorMono Nerd Font Mono" nil "my_header")
  (set-fontset-font "fontset-my_header" 'unicode "Hiragino Maru Gothic ProN" nil 'append)
)

(leaf ligature
  :doc "リガチャを実現させる"
  :ensure t
  :config
  (let ((ligatures '("|||>" "<|||" "<==>" "<!--" "####" "~~>" "***" "||=" "||>"
                     ":::" "::=" "=:=" "===" "==>" "=!=" "=>>" "=<<" "=/=" "!=="
                     "!!." ">=>" ">>=" ">>>" ">>-" ">->" "->>" "-->" "---" "-<<"
                     "<~~" "<~>" "<*>" "<||" "<|>" "<$>" "<==" "<=>" "<=<" "<->"
                     "<--" "<-<" "<<=" "<<-" "<<<" "<+>" "</>" "###" "#_(" "..<"
                     "..." "+++" "/==" "///" "_|_" "www" "&&" "^=" "~@" "~="
                     "~>" "~-" "**" "*>" "*/" "||" "|}" "|]" "|=" "|>" "|-" "{|"
                     "[|" "]#" "::" ":=" ":>" ":<" "$>" "==" "=>" "!=" "!!" ">:"
                     ">=" ">>" ">-" "-~" "-|" "->" "--" "-<" "<~" "<*" "<|" "<:"
                     "<$" "<=" "<>" "<-" "<<" "<+" "</" "#{" "#[" "#:" "#=" "#!"
                     "##" "#(" "#?" "#_" "%%" ".=" ".-" ".." ".?" "+>" "++" "?:"
                     "?=" "?." "??" ";;" "/*" "/=" "/>" "//" "__" "~~" "(*" "*)"
                     "\\\\" "://"))
        (monolisa-ligatures
         '(;; LIGA
           "<!---" "--->" "|||>" "<!--" "<|||" "<==>" ">>>=" "-->" "->>"
           "-<<" "!==" "#_(" "/==" "||>" "||=" "|->" "&=" "&^="
           "&^" "===" "==>" "=>>" "=<<" "=/=" ">->" ">=>" ">>="
           ">>=" "<--" "<->" "<-<" "<||" "<|>" "<=" "<==" "<=>"
           "<=<" "<<-" "<<=" "<~>" "<~~" "~~>" ">&-" "<&-" "&>>"
           "&>" "->" "-<" "-~" "!=" "#_" "/=" "|=" "|>"
           "==" "=>" ">-" ">=" "<-" "<|" "<~" "~-" "~@"
           "~=" "~>" "~~"
           ;; CALT
           "---" "'''" "\"\"\"" "..." "..<" "..=" "{|" "[|" ".?"
           "::" ":::" "::=" ":=" ":>" ":<" ";;" "!!" "!!."
           "!!!" "?." "?:" "??" "?=" "**" "***" "*>" "*/"
           "--" "-=" "*=" "+=" "%=" "#:" "#!" "#?" "##"
           "###" "####" "#=" "/*" "/>" "///" "//" "/**" "$("
           ">&" "<&" "&&" "|}" "|]" "&>" ".." ".=" "++"
           "+++" "+>" "=:=" "=!=" ">:" ">>" ">(" ">>>" "<("
           "<:" "<*" "<*>" "<$" "<$>" "<+" "<+>" "<>" "<<"
           "<<<" "</" "</>" "^=" "%%"
           ;; EXADECIMAL X (SS11)
           "0x0" "0x1" "0x2" "0x3" "0x4" "0x5" "0x6" "0x7" "0x8" "0x9"
           "0xa" "0xb" "0xc" "0xd" "0xe" "0xf"
           "0xA" "0xB" "0xC" "0xD" "0xE" "0xF"
           ;; THIN BACKSLASH (SS12)
           "\\\\"
           )))
    (ligature-set-ligatures '(fundamental-mode prog-mode markdown-mode org-mode nxml-mode) monolisa-ligatures))
  (global-ligature-mode t)
)

;; (nerd-icons-install-fonts) を1度だけ実行する
(leaf nerd-icons
  :doc "Nerd Fonds の表示に対応する"
  :ensure t)
;  :custom
;  (nerd-icons-font-family . "UDEV Gothic NFLG"))

;; (nerd-icons-insert)
;; 	abc
;;
;; (let ((nerd-icons-font-family "UDEV Gothic NFLG"))
;;   (nerd-icons-insert))
;; 	abcd

;;
;; Mode line
;;
(defvar my-mode-line-cleaner-alist nil
  "Alist for `clean-mode-line'.

When you add a new element to the alist, keep in mind that you
must pass the correct minor/major mode symbol and a string you
want to use in the modeline *in lieu of* the original.

Copied from https://www.masteringemacs.org/article/hiding-replacing-modeline-strings")
(defun my-mode-line-make-cleaner-alist ()
    ""
  `(;; Minor modes (start with 'space')
    (completion-preview-mode . "") ; CP
    (eldoc-mode         . "")    ; ElDoc
    (git-gutter-mode    . " γ")  ; GitGutter
    (nerd-icons-dired-mode . " ") ; nerd-icons-dired-mode
    (outline-minor-mode . " ο")  ; Outl
    (projectile-mode    . " π")  ; Projectile
    (rainbow-mode       . "  ") ; Rbow
    (which-key-mode     . "")    ; WK
    (yas-minor-mode     . " σ")  ; yes / σ for snippet
    ;; Major modes
    ;    (lisp-interaction-mode . "Li")
    ))
(setq my-mode-line-cleaner-alist (my-mode-line-make-cleaner-alist))

;; Show Git branch information to mode-line
;; (let ((cell (or (memq 'mode-line-position mode-line-format)
;; 		(memq 'mode-line-buffer-identification mode-line-format)))
;;       (newcdr '(:eval (my/update-git-branch-mode-line))))
;;   (unless (member newcdr mode-line-format)
;;     (setcdr cell (cons newcdr (cdr cell)))))

;; (defun my/update-git-branch-mode-line ()
;;   "Copied from https://syohex.hatenablog.com/entry/20130201/1359731697"
;;   (let* ((branch (replace-regexp-in-string
;;                   "[\r\n]+\\'" ""
;;                   (shell-command-to-string "git symbolic-ref -q HEAD")))
;;          (mode-line-str (if (string-match "^refs/heads/" branch)
;;                             (format "[%s]" (substring branch 11))
;;                           "[Not Repo]")))
;;     (propertize mode-line-str
;;                 'face '((:foreground "Dark green" :weight bold)))))

(defun my-clean-mode-line ()
  (interactive)
  (cl-loop for cleaner in my-mode-line-cleaner-alist
           do (let* ((mode (car cleaner))
                     (mode-str (cdr cleaner))
                     (old-mode-str (cdr (assq mode minor-mode-alist))))
                (when old-mode-str
                  (setcar old-mode-str mode-str))
                ;; major mode
                (when (eq mode major-mode)
                  (setq mode-name mode-str)))))

(add-hook 'after-change-major-mode-hook #'my-clean-mode-line)

;;
;; init-local.el
;;
(let ((init-local (expand-file-name "init-local.el" user-emacs-directory)))
  (when (file-exists-p init-local)
    (load init-local)))

(provide 'init)

;;; init.el ends here
