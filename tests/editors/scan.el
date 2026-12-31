;;; tests/editors/scan.el — prints the tokens that ridgun-mode gives to a file, one `line:col:len:class` each.
;; usage: emacs -Q --batch -l tests/editors/scan.el -- <prelude-file> <file>
;; The names are read as the mode reads them (buffer, imports next to it or in the project, prelude).
;; aspect: result
(let* ((root (expand-file-name "../.." (file-name-directory load-file-name)))
       (args (cdr (member "--" command-line-args))))
  (add-to-list 'load-path (expand-file-name "tools/editors/emacs" root))
  (require 'ridgun-mode)
  (setq ridgun-prelude-source (with-temp-buffer (insert-file-contents (car args)) (buffer-string)))
  (with-temp-buffer
    (insert-file-contents (cadr args))
    (setq default-directory (file-name-directory (expand-file-name (cadr args))))
    (ridgun-mode)
    (dolist (tk (ridgun-scan-with-table (buffer-string) (ridgun--table)))
      (princ (format "%d:%d:%d:%s\n" (1+ (nth 0 tk)) (nth 1 tk) (nth 2 tk) (nth 3 tk))))))
