;;; tests/editors/emacs-faces.el — the faces `ridgun-mode' puts in a buffer are the classes of the scanner.
;; usage: emacs -Q --batch -l tests/editors/emacs-faces.el -- <prelude-file> <file>...
;; The buffer is fontified by `font-lock-ensure' (region by region, as an editor does) and each
;; token is read back with `get-text-property'; the expected class comes from one scan of the
;; whole text. Prints one line by file and `FAIL` lines; exits 1 on a difference.
;; aspect: result, neighbours
(let* ((root (expand-file-name "../.." (file-name-directory load-file-name)))
       (args (cdr (member "--" command-line-args)))
       (fails 0))
  (add-to-list 'load-path (expand-file-name "tools/editors/emacs" root))
  (require 'ridgun-mode)
  (setq ridgun-prelude-source (with-temp-buffer (insert-file-contents (car args)) (buffer-string)))
  (dolist (f (cdr args))
    (with-temp-buffer
      (insert-file-contents f)
      (setq default-directory (file-name-directory (expand-file-name f)))
      (ridgun-mode)
      (let* ((expected (ridgun-scan-with-table (buffer-string) (ridgun--table)))
             (bad 0) (shown 0))
        ;; in pieces of 1500 characters, as `jit-lock' does
        (let ((p (point-min)))
          (while (< p (point-max))
            (font-lock-ensure p (min (point-max) (+ p 1500)))
            (setq p (+ p 1500))))
        (goto-char (point-min))
        (let ((line 0))
          (dolist (tk expected)
            (when (> (nth 0 tk) line)
              (forward-line (- (nth 0 tk) line))
              (setq line (nth 0 tk)))
            (let ((want (cdr (assq (nth 3 tk) ridgun--class-faces)))
                  (got (get-text-property (+ (point) (nth 1 tk)) 'face)))
              (unless (eq want got)
                (cl-incf bad)
                (when (< shown 5)
                  (cl-incf shown)
                  (princ (format "FAIL %s:%d:%d class=%s want=%s got=%s\n" f (1+ (nth 0 tk)) (nth 1 tk) (nth 3 tk) want got)))))))
        (princ (format "%s: %d tokens, %d wrong\n" f (length expected) bad))
        (cl-incf fails bad))))
  (kill-emacs (if (> fails 0) 1 0)))
