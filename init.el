;;;; Emacs の設定 --- 安宅正之 (Masayuki Ataka)
;; Since: 1998-09-??
;; Git: 2021-12-28 (Tue)

;;
;; Edit Options
;;
(tool-bar-mode -1)
(column-number-mode t)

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

;; C-h prefix
(define-key help-map "/" 'ispell-complete-word)

;; C-c prefix
(define-key mode-specific-map "c" 'compile)
(define-key mode-specific-map "f" 'find-dired)
(define-key mode-specific-map "g" 'grep)
(define-key mode-specific-map "o" 'occur)
(define-key mode-specific-map "p" 'package-list-packages)
(define-key mode-specific-map "u" 'browse-url-at-point)
(define-key mode-specific-map "U" 'quickurl-browse-url-ask)

;;
(provide 'init)

;;; init.el ends here
