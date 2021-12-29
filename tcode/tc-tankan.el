;;; tc-tankan.el
;;; 使い方:
;;;    tcode-kanakan-inv-make-dictionary
;;;        逆さ読みかな漢字変換辞書を作る
;;;    tcode-tankan-make-dictionary
;;;        単漢字辞書を作る
;;;    tcode-tankan-make-char-certain-region
;;;        region 中の漢字を certain にする
;;;    tcode-tankan-make-char-uncertain-region
;;;        region 中の漢字を uncertain にする

(require 'tc-mazegaki)

(defvar tcode-tankan-dictionary-name "tankan.rev"
  "単漢字辞書のファイル名。")

(defvar tcode-kanakan-inv-dictionary-name "kanakan.inv"
  "逆さ読みかな漢字変換辞書のファイル名。")

;;; 単漢字辞書のバッファ名
(defconst tcode-tankan-buffer-name " *tcode: tankan dictionary*")

;;; 逆さ読みかな漢字変換辞書のバッファ名
(defconst tcode-kanakan-inv-buffer-name " *tcode: kanakan inv dictionary*")

;;; 混ぜ書きによる読みと候補のリストを保持する変数
(defvar tcode-tankan-mazegaki-kouho-list nil)

;;; 読みから推定される逆さ読みのリストを保持する変数
(defvar tcode-kanakan-inv-yomi-candidates nil)

;;; 逆さ読みかな漢字辞書を調査した文字列のキャッシュ
(defvar tcode-kanakan-inv-yomi-cache nil)

;;; overwrite tcode-mazegaki-* functions
(or (fboundp 'tcode-mazegaki-search-yomi-org)
    (fset 'tcode-mazegaki-search-yomi-org
	  (symbol-function 'tcode-mazegaki-search-yomi)))
(defun tcode-mazegaki-search-yomi (yomi)
  "現在のバッファから YOMI を見つけ、 point を移動する。
見つからない場合は、 point はその YOMI があるべき場所に移動する。"
  (if (tcode-mazegaki-search-yomi-org yomi)
      ;; mazegaki.dic にある場合はそれを使う
      (setq tcode-tankan-mazegaki-kouho-list
	    (cons yomi (nreverse (car (tcode-tankan-get-entries)))))
    ;; mazegaki.dic にない場合は kanakan.inv から調べる
    (save-excursion
      (tcode-set-work-buffer tcode-kanakan-inv-buffer-name
			     tcode-kanakan-inv-dictionary-name)
      (if (and tcode-kanakan-inv-yomi-cache
	       (<= (length yomi) (length tcode-kanakan-inv-yomi-cache))
	       (equal yomi (substring tcode-kanakan-inv-yomi-cache
				      (- (length yomi)))))
	  nil ;; 以前に調査した読みを短くしたもの
	(setq tcode-kanakan-inv-yomi-cache yomi)
	;; tcode-kanakan-inv-yomi-candidates に読みの候補を持たせる
	(setq tcode-kanakan-inv-yomi-candidates nil)
	(tcode-kanakan-inv-search-yomi-iter
	 yomi 0 "" (point-min) (point-max)
	 (tcode-tankan-yomi-internal yomi t)))
      (setq tcode-tankan-mazegaki-kouho-list nil)
      (let* ((l (cdr (assq (length yomi) tcode-kanakan-inv-yomi-candidates)))
	     (yomi (if (string-match "―$" yomi)
		       (substring yomi 0 (- (length "―")))
		     yomi))
	     (as-jukujiku (string-match "^\\(\\cH\\|\\cK\\)+$" yomi)))
	(while l
	  (if (tcode-mazegaki-search-yomi-org (car l))
	      (tcode-tankan-push-candidates
	       yomi (car (tcode-tankan-get-entries)) as-jukujiku))
	  (setq l (cdr l))))
      (setq tcode-tankan-mazegaki-kouho-list
	    (cons yomi tcode-tankan-mazegaki-kouho-list))))
  (cdr tcode-tankan-mazegaki-kouho-list))

(or (fboundp 'tcode-mazegaki-get-kouho-list-org)
    (fset 'tcode-mazegaki-get-kouho-list-org
	  (symbol-function 'tcode-mazegaki-get-kouho-list)))
(defun tcode-mazegaki-get-kouho-list ()
  "現在の読みから候補のリストを作る。"
  (cdr tcode-tankan-mazegaki-kouho-list))

(or (fboundp 'tcode-mazegaki-get-number-of-kouho-org)
    (fset 'tcode-mazegaki-get-number-of-kouho-org
	  (symbol-function 'tcode-mazegaki-get-number-of-kouho)))
(defun tcode-mazegaki-get-number-of-kouho ()
  "現在の読みの候補の数を得る。"
  (length (cdr tcode-tankan-mazegaki-kouho-list)))

(or (fboundp 'tcode-mazegaki-gakusyu-org)
    (fset 'tcode-mazegaki-gakusyu-org
	  (symbol-function 'tcode-mazegaki-gakusyu)))
(defun tcode-mazegaki-gakusyu (kouho)
  "現在の読みの KOUHO を学習する。
ただし、学習する候補は、変数 `tcode-mazegaki-gakusyu-kouho-offset' で
指定した数よりも順序が後のもののみ。"
  (if tcode-mazegaki-in-katuyou
      (setq kouho
	    (substring kouho
		       0
		       (- (length (tcode-mazegaki-construct-yomi
				   tcode-mazegaki-current-offset))))))
  (if (let ((l (cdr tcode-tankan-mazegaki-kouho-list))
	    (i 0))
	(while (and (< i tcode-mazegaki-gakusyu-kouho-offset)
		    (not (equal kouho (car l))))
	  (setq l (cdr l)
		i (1+ i)))
	(= i tcode-mazegaki-gakusyu-kouho-offset))
      (save-excursion
	(tcode-mazegaki-switch-to-dictionary)
	(if (tcode-mazegaki-search-yomi-org
	     (car tcode-tankan-mazegaki-kouho-list))
	    (delete-region (point)
			   (progn (forward-line) (point))))
	(insert (car tcode-tankan-mazegaki-kouho-list) " /")
	(let ((l (cdr tcode-tankan-mazegaki-kouho-list))
	      (i 0))
	  (while (< i tcode-mazegaki-gakusyu-kouho-offset)
	    (insert (car l) "/")
	    (setq l (cdr l)
		  i (1+ i)))
	  (insert kouho "/")
	  (while l
	    (or (equal (car l) kouho)
		(insert (car l) "/"))
	    (setq l (cdr l)))
	  (insert "\n")))))

(defun tcode-kanakan-inv-make-dictionary (mazegaki-dic)
  (interactive "fmazegaki.dic: ")
  (let ((l nil) yomi kouho percent max)
    (tcode-set-work-buffer tcode-kanakan-inv-buffer-name
			   tcode-kanakan-inv-dictionary-name
			   nil t)
    (erase-buffer)
    (insert-file-contents mazegaki-dic)
    (goto-char (point-min))
    (setq percent 0
	  max (point-max))
    (while (search-forward-regexp "^\\([ぁ-んー]+―?\\) \\(.*\\)$" nil t)
      (if (/= percent (/ (* (point) 100) max))
	  (message "parsing %3d%%" (setq percent (/ (* (point) 100) max))))
      (setq yomi (match-string 1)
	    kouho (match-string 2)
	    l (cons (cons (tcode-tankan-invert-str yomi)
			  kouho)
		    l)))
    (erase-buffer)
    (message "sorting entries...")
    (setq l (sort l (lambda (x y) (string< (car x) (car y)))))
    (while l
      (insert (car (car l)) " " (cdr (car l)) "\n")
      (setq l (cdr l)))
    (tcode-save-buffer tcode-kanakan-inv-buffer-name
		       tcode-kanakan-inv-dictionary-name
		       t)
    ))

(defun tcode-tankan-invert-str (str)
  (apply 'string (nreverse (string-to-list str))))

(defun tcode-tankan-make-dictionary (kihon-yomi)
  (interactive "fpd_kihon.yom: ")
  (let ((tab (make-vector (* 94 94) nil))
	percent max c l code yomi)
    (tcode-set-work-buffer tcode-tankan-buffer-name
			   tcode-tankan-dictionary-name
			   nil t)
    (erase-buffer)
    (insert-file-contents kihon-yomi)
    (goto-char (point-min))
    (while (search-forward-regexp "\\(\\cC\\)<\\cH+>\\(々\\)<\\cH+>" nil t)
      (goto-char (match-beginning 2))
      (delete-char 1)
      (insert (match-string 1)))
    (goto-char (point-min))
    (setq max (point-max)
	  percent 0)
    (while (search-forward-regexp "\\(\\cC\\)<\\([^>]+\\)>" nil t)
      (if (/= percent (/ (* (point) 100) max))
	  (message "parsing %3d%%" (setq percent (/ (* (point) 100) max))))
      (setq c (string-to-char (match-string 1))
	    yomi (match-string 2)
	    l (split-char c)
	    code (+ (* 94 (- (nth 1 l) ?!)) (- (nth 2 l) ?!))
	    l (aref tab code))
      (or (member yomi l)
	  (aset tab code (cons yomi l))))
    (erase-buffer)
    (let ((i 0)
	  (n (length tab)))
      (while (< i n)
	(if (not (aref tab i))
	    nil
	  (insert (make-char 'japanese-jisx0208
			     (+ ?! (/ i 94))
			     (+ ?! (% i 94)))
		  " /")
	  (mapcar (lambda (x) (insert x "/"))
		  (aref tab i))
	  (insert "\n"))
	(setq i (1+ i))))
    (tcode-save-buffer tcode-tankan-buffer-name
		       tcode-tankan-dictionary-name
		       t)
    ))

(defun tcode-tankan-make-char-certain-region (beg end)
  (interactive "r")
  (save-excursion
    (let (s (l (string-to-list (buffer-substring beg end))))
      (tcode-set-work-buffer tcode-tankan-buffer-name
			     tcode-tankan-dictionary-name)
      (while l
	(setq s (char-to-string (car l))
	      l (cdr l))
	(if (and (string-match "\\cC" s)
		 (tcode-mazegaki-search-yomi-org s))
	    (let ((end (progn (end-of-line) (point))))
	      (beginning-of-line)
	      (forward-char 2)
	      (insert "/")
	      (if (search-forward "//" end t)
		  (delete-char -1))
	      )))
      (tcode-save-buffer tcode-tankan-buffer-name
			 tcode-tankan-dictionary-name
			 t)
      )))

(defun tcode-tankan-make-char-uncertain-region (beg end)
  (interactive "r")
  (save-excursion
    (let (s (l (string-to-list (buffer-substring beg end))))
      (tcode-set-work-buffer tcode-tankan-buffer-name
			     tcode-tankan-dictionary-name)
      (while l
	(setq s (char-to-string (car l))
	      l (cdr l))
	(if (and (string-match "\\cC" s)
		 (tcode-mazegaki-search-yomi-org s))
	    (let ((end (progn (end-of-line) (point))))
	      (beginning-of-line)
	      (forward-char 2)
	      (if (search-forward "//" end t)
		  (delete-char -1))
	      )))
      (tcode-save-buffer tcode-tankan-buffer-name
			 tcode-tankan-dictionary-name
			 t)
      )))

(defun tcode-tankan-yomi-internal (yomi &optional inverse)
  (save-excursion
    (tcode-set-work-buffer tcode-tankan-buffer-name
			   tcode-tankan-dictionary-name)
    (let ((l nil) x y tmp tmp2
	  (seion '((?か ?が) (?き ?ぎ) (?く ?ぐ) (?け ?げ) (?こ ?ご)
		   (?さ ?ざ) (?し ?じ) (?す ?ず) (?せ ?ぜ) (?そ ?ぞ)
		   (?た ?だ) (?ち ?ぢ) (?つ ?づ) (?て ?で) (?と ?ど)
		   (?は ?ば ?ぱ)
		   (?ひ ?び ?ぴ)
		   (?ふ ?ぶ ?ぷ)
		   (?へ ?べ ?ぺ)
		   (?ほ ?ぼ ?ぽ))))
      (setq l (mapcar (lambda (c)
			(cons c
			      (if (tcode-mazegaki-search-yomi-org
				   (char-to-string c))
				  (tcode-tankan-get-entries)
				nil)))
		      (string-to-list yomi))
	    l (nreverse l)
	    tmp l)
      (while tmp
	(if (not (eq ?々 (car (car tmp))))
	    nil ;; next
	  ;; repeat 3 times
	  (and (setq y nil tmp2 (cdr tmp))
	       (<= ?ぁ (car (car tmp2))) (<= (car (car tmp2)) ?ん)
	       (setq y (cons (car (car tmp2)) y) tmp2 (cdr tmp2))
	       (<= ?ぁ (car (car tmp2))) (<= (car (car tmp2)) ?ん)
	       (setq y (cons (car (car tmp2)) y) tmp2 (cdr tmp2))
	       (<= ?ぁ (car (car tmp2))) (<= (car (car tmp2)) ?ん)
	       (setq y (cons (car (car tmp2)) y)))
	  (if (null y)
	      (if (cdr tmp)
		  (setcdr (car tmp) (mapcar 'copy-list (cdr (nth 1 tmp)))))
	    (setq tmp2 nil)
	    (while y
	      (setq x (or (assq (car y) seion) (list (car y)))
		    y (cdr y))
	      (while x
		(setq tmp2 (cons (apply 'string (cons (car x) y))
				 tmp2)
		      x (cdr x))))
	    (if (nth 2 (car tmp)) ;; Is 々 certain?
		(setq tmp2 (list nil tmp2))
	      (setq tmp2 (list tmp2)))
	    (setcdr (car tmp) tmp2))
	  )
	(setq tmp (cdr tmp)))
      (if inverse
	  (mapcar (lambda (cell)
		    (setcdr cell
			    (mapcar (lambda (l)
				      (mapcar 'tcode-tankan-invert-str l))
				    (cdr cell)))
		    cell)
		  l)
	(nreverse l)))))

(defun tcode-tankan-get-entries ()
  (let ((l nil)
	s ret)
    (beginning-of-line)
    (search-forward " /")
    (while (not (eolp))
      (setq s (buffer-substring
	       (point)
	       (progn (skip-chars-forward "^/")
		      (point))))
      (forward-char 1)
      (if (equal "" s)
	  (setq ret (cons l ret)
		l nil)
	(setq l (cons s l))))
    (if l (setq ret (cons l ret)))
    (nreverse ret)))

(defun tcode-kanakan-inv-search-yomi-iter (yomi level prefix beg end yomi-inv)
  (if (equal prefix (buffer-substring beg
				      (progn (goto-char beg)
					     (skip-chars-forward "^ ")
					     (point))))
      (let ((cell (assq level tcode-kanakan-inv-yomi-candidates)))
	(if (null cell)
	    (setq cell (list level prefix)
		  tcode-kanakan-inv-yomi-candidates
		  (cons cell tcode-kanakan-inv-yomi-candidates))
	  (setcdr cell (cons prefix (cdr cell))))))
  (let ((l (if (null yomi-inv)
	       nil
	     (or (append (nth 1 (car yomi-inv)) ;; uncertain
			 (nth 2 (car yomi-inv)) ;; certain
			 )
		 ;; 読みがない字
		 (list (char-to-string (car (car yomi-inv)))))))
	prefix2 range)
    (while l
      (setq prefix2 (concat prefix (car l))
	    range (tcode-tankan-find-region prefix2 beg end))
      (if range
	  (tcode-kanakan-inv-search-yomi-iter
	   yomi (1+ level) prefix2 (car range) (cdr range) (cdr yomi-inv)))
      (setq l (cdr l)))))

(defun tcode-tankan-push-candidates (yomi l &optional jukujiku)
  (while l
    (if (and (not (member (car l) tcode-tankan-mazegaki-kouho-list))
	     (not (equal yomi (car l)))
	     (tcode-tankan-candidate-is-valid yomi (car l) jukujiku))
	(setq tcode-tankan-mazegaki-kouho-list
	      (cons (car l) tcode-tankan-mazegaki-kouho-list)))
    (setq l (cdr l))))

(defun tcode-tankan-make-regexp (l &optional as-uncertain)
  (concat "^"
	  (mapconcat
	   (lambda (x)
	     (if (null (cdr x))
		 (regexp-quote (char-to-string (car x)))
	       (concat "\\("
		       (mapconcat 'identity
				  (append (list (char-to-string (car x)))
					  (nth 1 x)
					  (if as-uncertain
					      (nth 2 x)
					    nil))
				  "\\|")
		       "\\)")
	       ))
	   l
	   nil)
	  "―?$"))

(defun tcode-tankan-candidate-is-valid (yomi kouho &optional jukujiku)
  (let ((l (tcode-tankan-yomi-internal kouho)))
    (or (string-match (tcode-tankan-make-regexp l) yomi)
	(and jukujiku
	     (not (string-match (tcode-tankan-make-regexp l t) yomi))))))

(defun tcode-tankan-find-region (prefix min max)
  (let ((n (length prefix))
	(not-found t)
	mid minmax maxmin s)
    ;; search yomi starting with prefix
    (while (and (< min max) not-found)
      (goto-char (/ (+ min max) 2)) 
      (beginning-of-line)
      (setq mid (point))
      (skip-chars-forward "^ " (+ n mid))
      (setq s (buffer-substring mid (point)))
      (cond ((string< s prefix)
	     (forward-line)
	     (setq min (point)))
	    ((string< prefix s)
	     (setq max mid))
	    (t
	     (setq not-found nil))))
    (if not-found
	nil
      (setq minmax mid
	    maxmin mid)
      (while (< min minmax)
	(goto-char (/ (+ min minmax) 2))
	(beginning-of-line)
	(setq mid (point))
	(skip-chars-forward "^ " (+ n mid))
	(setq s (buffer-substring mid (point)))
	(cond ((string< s prefix)
	       (forward-line)
	       (setq min (point)))
	      (t
	       (setq minmax mid))))
      (while (< maxmin max)
	(goto-char (/ (+ maxmin max) 2))
	(beginning-of-line)
	(setq mid (point))
	(skip-chars-forward "^ " (+ n mid))
	(setq s (buffer-substring mid (point)))
	(cond ((string= prefix s)
	       (forward-line)
	       (setq maxmin (point)))
	      (t
	       (setq max mid))))
      (cons min max))))

;;; tc-tankan.el ends here
