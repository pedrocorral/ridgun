;;; ridgun-scan.el --- Token classes of Ridgun source (FR-TOOL-004, ADR-0023) -*- lexical-binding: t; -*-

;; @implements FR-TOOL-004
;;; Commentary:
;; The same rule as tools/editors/vscode/ridgun-scan.js, written in Emacs Lisp.  The names of a
;; file are read from its signatures, from the files it imports and from the prelude, and
;; every token of the text gets a class.  `ridgun-scan-string' gives a list of
;; (LINE COL LEN CLASS), lines from 0, in the order of the text; tests/editors compares it
;; with the scanner of VS Code.  The two files must be changed together.
;;; Code:

(require 'cl-lib)
(require 'subr-x)

(defconst ridgun-scan--decl
  '("fn" "op" "arch" "idem" "module" "agent" "hardware" "global" "type" "opaque" "expand" "import"))
(defconst ridgun-scan--sig-decl '("fn" "op" "arch" "idem"))
(defconst ridgun-scan--keywords
  '("fn" "op" "arch" "idem" "module" "agent" "hardware" "global" "context" "shared" "atomic"
    "type" "opaque" "expand" "import" "as" "with" "do" "otherwise" "mut" "where" "sink" "region" "limit"))
(defconst ridgun-scan--opwords '("and" "or" "xor" "not" "shl" "shr" "rotl" "rotr"))
(defconst ridgun-scan--prims
  '("Int" "Real" "Bool" "String" "Char" "Unit" "Tensor" "Agent" "Reply" "Seq" "U8" "U16" "U32" "U64"
    "I8" "I16" "I32" "I64" "USize" "Maybe" "SysOs" "SysArch"))
(defconst ridgun-scan--builtins
  (split-string
   (concat
    "block_as_list block_made file_put group_pick group_pick_two asked_word free_word may_wait map_in_place part_end part_first part_taken range_ended range_offered rest_given_back told page_opened pages_spanned place_written start ask pra_crossed region_part_at region_part_written_at region_places region_read_at region_stacked region_tensor region_written_at reply_closed reply_made reply_put reply_taken pra_close pra_fault pra_queue_made pra_queue_put pra_queue_taken pra_queue_tried tensor_from_list tensor_to_list thread_here "
    "cli_args stop agent_alive agent_dropped agent_flush "
    "agent_state send_to ask_to receive_from "
    "try_receive_from receive_from_timeout str_len list_len list_nth_or list_last_or list_drop sort_by_ints sort_by_texts "
    "str_char_at str_slice char_from_code str_concat int_to_str str_to_int int_to_real real_to_bits "
    "real_from_bits real_to_int real_round real_floor tensor_sum tensor_bytes tensor_put_le16 "
    "tensor_put_le32 tensor_put_le64 tensor_put_be16 tensor_put_be32 tensor_put_be64 tensor_get_le16 "
    "tensor_get_le32 tensor_get_le64 tensor_get_be16 tensor_get_be32 tensor_get_be64 "
    "tensor_u16_from_bytes tensor_u32_from_bytes tensor_interleave tensor_min tensor_max real_ceil "
    "str_starts_with str_contains read_file load_rg_source read_bytes write_bytes write_file "
    "shell_exec map seq_map par_map filter seq_filter par_filter fold list_dir file_lstat sys_os "
    "sys_arch sys_mkdir sys_chmod sys_exec sys_chdir sys_getcwd sys_getenv sys_hasenv sys_setenv sys_exit "
    "sys_getuid sys_getgid sys_getpid sys_time_ms sys_time_ns sys_wall_time_ms crc32_range "
    "siphash13_range siphash13_range_low tensor_from_str tensor_u8_from_list tensor_to_str "
    "sys_read_into sys_write_from sys_deadline_ms sys_remaining_ms sys_sleep_ms sys_open_mode "
    "sys_open sys_close sys_read_fd sys_write_fd sys_poll sys_terminate sys_kill sys_call sys_pipe "
    "sys_waitpid sys_username sys_user_groups sys_lookup_uid_gid sys_setresgid sys_setgroups "
    "sys_setresuid sys_execve remove_file remove_dir rename_path net_connect net_listen net_accept "
    "net_send net_recv_into net_recv net_shutdown net_option net_local_port net_peer_ip net_resolve "
    "sys_read_pass cmm_live_blocks cmm_cond_spared cmm_cond_freed cmm_same_ptr "
    "cpu_aesd cpu_aesdec cpu_aesdeclast cpu_aese cpu_aesenc cpu_aesenclast cpu_aesimc "
    "cpu_aesmc cpu_pclmulqdq cpu_pmull cpu_sha256h cpu_sha256h2 cpu_sha256msg1 cpu_sha256msg2 "
    "cpu_sha256rnds2 cpu_sha256su0 cpu_sha256su1 group_as_u16 group_as_u32 group_as_u64 "
    "group_as_u8 group_u16 group_u32 group_u64 group_u8 clmul clmulhi mulhi "
    "echo out send to receive try_receive agent_of")
   " "))

;; token: [COL LEN KIND TEXT CLS SID]
(defsubst ridgun-scan--tok (col len kind text &optional cls sid) (vector col len kind text cls sid))
(defsubst ridgun-scan--col (tk) (aref tk 0))
(defsubst ridgun-scan--len (tk) (aref tk 1))
(defsubst ridgun-scan--kind (tk) (aref tk 2))
(defsubst ridgun-scan--text (tk) (aref tk 3))
(defsubst ridgun-scan--cls (tk) (aref tk 4))
(defsubst ridgun-scan--set-cls (tk c) (aset tk 4 c))
(defsubst ridgun-scan--sid (tk) (aref tk 5))

;; ---- lexer ---------------------------------------------------------------
;; The column of the `}' that ends the code a `{' at K opens in a text of RAW, as the compiler
;; reads it: braces inside it nest, and a text inside it (with code of its own) or a text in single
;; quotes is passed whole; nil when the line ends first.
(defun ridgun-scan--code-end (raw k)
  (let ((n (length raw)) (depth 0))
    (catch 'found
      (while (< k n)
        (let ((c (aref raw k)))
          (cond
           ((eq c ?{) (cl-incf depth))
           ((eq c ?}) (cl-decf depth) (when (= depth 0) (throw 'found k)))
           ((eq c ?\") (setq k (ridgun-scan--text-end raw (1+ k))) (unless k (throw 'found nil)))
           ((eq c ?') (setq k (cl-position ?' raw :start (1+ k))) (unless k (throw 'found nil)))))
        (cl-incf k))
      nil)))

;; The column of the `"' that closes a text of RAW whose body starts at K; nil when the line ends
;; first.
(defun ridgun-scan--text-end (raw k)
  (let ((n (length raw)))
    (catch 'found
      (while (< k n)
        (let ((c (aref raw k)))
          (cond
           ((eq c ?\\) (setq k (+ k 2)))
           ((and (< (1+ k) n) (memq c '(?{ ?})) (eq (aref raw (1+ k)) c)) (setq k (+ k 2)))
           ((eq c ?{) (let ((e (ridgun-scan--code-end raw k)))
                        (unless e (throw 'found nil))
                        (setq k (1+ e))))
           ((eq c ?\") (throw 'found k))
           (t (cl-incf k)))))
      nil)))

(defun ridgun-scan--lex (text)
  "Tokens of TEXT: a list with one list of tokens for each line."
  (let ((in-str nil) (sid 0) (out nil))
    (dolist (raw (split-string text "\n"))
      (let ((toks nil) (i 0) (n (length raw)))
        (cl-labels
            ((push-tok (col len kind &optional cls s)
               (let ((tk (ridgun-scan--tok col len kind (substring raw col (+ col len)) cls s)))
                 (push tk toks) tk))
             (str-body (q)
               (let ((start i))
                 (cl-labels ((flush () (when (> i start) (push-tok start (- i start) 'str 'string sid))))
                   (catch 'done
                     (while (< i n)
                       (let ((c (aref raw i)))
                         (cond
                          ((and (eq q ?\") (eq c ?\\) (< (1+ i) n))
                           (flush) (push-tok i 2 'str 'escape sid) (setq i (+ i 2) start i))
                          ((and (eq q ?\")
                                (or (string-prefix-p "{{" (substring raw i (min n (+ i 2))))
                                    (string-prefix-p "}}" (substring raw i (min n (+ i 2))))))
                           (flush) (push-tok i 2 'str 'escape sid) (setq i (+ i 2) start i))
                          ((and (eq q ?\") (eq c ?{)
                                (let ((j (ridgun-scan--code-end raw i)))
                                  (when (and j (> j 0))
                                    (flush) (push-tok i (1+ (- j i)) 'str 'interp sid)
                                    (setq i (1+ j) start i) t))))
                          ((eq c q) (cl-incf i) (flush) (setq in-str nil) (throw 'done nil))
                          (t (cl-incf i)))))
                     (flush))))))
          (when in-str (str-body in-str))
          (catch 'eol
            (while (< i n)
              (let ((c (aref raw i)))
                (cond
                 ((memq c '(?\s ?\t ?\r)) (cl-incf i))
                 ((and (eq c ?-) (< (1+ i) n) (eq (aref raw (1+ i)) ?-))
                  (push-tok i (- n i) 'comment 'comment) (setq i n) (throw 'eol nil))
                 ((or (eq c ?\") (eq c ?'))
                  (cl-incf sid) (setq in-str c) (push-tok i 1 'str 'string sid) (cl-incf i) (str-body c))
                 ((and (<= ?0 c ?9)
                       (string-match "\\`\\(0x[0-9A-Fa-f_]+\\|[0-9][0-9_]*\\(?:\\.[0-9]+\\)?\\(?:KB\\|MB\\|GB\\|ms\\|min\\|s\\)?\\)" (substring raw i))
                       (let ((e (+ i (match-end 0))))
                         (or (>= e n) (not (string-match-p "[A-Za-z0-9]" (string (aref raw e)))))))
                  (let ((e (+ i (match-end 0)))) (push-tok i (- e i) 'num 'number) (setq i e)))
                 ((or (<= ?A c ?Z) (<= ?a c ?z) (eq c ?_))
                  (let ((j (1+ i)))
                    (while (and (< j n) (string-match-p "[A-Za-z0-9_]" (string (aref raw j)))) (cl-incf j))
                    (if (and (< (1+ j) n) (eq (aref raw j) ?.) (string-match-p "[A-Za-z_]" (string (aref raw (1+ j)))))
                        (progn (push-tok i (- j i) 'qual) (setq i (1+ j)))
                      (push-tok i (- j i)
                                (cond ((string= (substring raw i j) "_") 'wild)
                                      ((<= ?A c ?Z) 'up) (t 'word)))
                      (setq i j))))
                 (t
                  (let ((s (cl-find-if (lambda (k) (string-prefix-p k (substring raw i)))
                                       '("||." "..." "=>" "->" "::" "==" "!=" "<=" ">=" "||" "|."))))
                    (cond
                     (s (push-tok i (length s) 'sym) (setq i (+ i (length s))))
                     ((cl-find c "=|+-*/%@^<>:") (push-tok i 1 'sym) (cl-incf i))
                     ((memq c '(?\( ?\[ ?{)) (push-tok i 1 'open) (cl-incf i))
                     ((memq c '(?\) ?\] ?})) (push-tok i 1 'close) (cl-incf i))
                     ((eq c ?,) (push-tok i 1 'comma) (cl-incf i))
                     (t (cl-incf i))))))))))
        (push (nreverse toks) out)))
    (nreverse out)))

(defun ridgun-scan--mark-comments (lines)
  (dolist (toks lines)
    (let (extra)
      (dolist (tk toks)
        (when (eq (ridgun-scan--kind tk) 'comment)
          (let ((s (ridgun-scan--text tk)) (pos 0))
            (while (string-match "@\\(?:implements\\|tests\\|mitigates\\)[ \t\n]+[A-Z]+-[A-Z0-9-]+" s pos)
              (push (ridgun-scan--tok (+ (ridgun-scan--col tk) (match-beginning 0))
                                      (- (match-end 0) (match-beginning 0)) 'comment
                                      (match-string 0 s) 'marker)
                    extra)
              (setq pos (match-end 0))))))
      (when extra (setcdr (last toks) (nreverse extra))))))

;; ---- atoms -------------------------------------------------------------
;; atom: (KIND TEXT TOKS)
(defun ridgun-scan--atoms (toks)
  (let ((v (vconcat toks)) (i 0) atoms)
    (while (< i (length v))
      (let* ((tk (aref v i)) (k (ridgun-scan--kind tk)))
        (cond
         ((eq k 'open)
          (let ((d 0) (j i))
            (catch 'brk
              (while (< j (length v))
                (cond ((eq (ridgun-scan--kind (aref v j)) 'open) (cl-incf d))
                      ((and (eq (ridgun-scan--kind (aref v j)) 'close) (= (cl-decf d) 0)) (throw 'brk nil)))
                (cl-incf j)))
            (setq j (min j (1- (length v))))
            (push (list 'slot nil (cl-coerce (cl-subseq v i (1+ j)) 'list)) atoms)
            (setq i (1+ j))))
         ((eq k 'str)
          (let ((j i))
            (while (and (< j (length v)) (eq (ridgun-scan--kind (aref v j)) 'str)
                        (eql (ridgun-scan--sid (aref v j)) (ridgun-scan--sid tk)))
              (cl-incf j))
            (push (list 'slot nil (cl-coerce (cl-subseq v i j) 'list)) atoms)
            (setq i j)))
         ((and (eq k 'up) (< (1+ i) (length v)) (eq (ridgun-scan--kind (aref v (1+ i))) 'sym)
               (string= (ridgun-scan--text (aref v (1+ i))) "..."))
          (push (list 'slot nil (list tk (aref v (1+ i)))) atoms) (setq i (+ i 2)))
         ((eq k 'word) (push (list 'word (ridgun-scan--text tk) (list tk)) atoms) (cl-incf i))
         ((and (eq k 'sym) (not (member (ridgun-scan--text tk) '("=>" "->"))))
          (push (list 'sym (ridgun-scan--text tk) (list tk)) atoms) (cl-incf i))
         (t (push (list 'slot nil (list tk)) atoms) (cl-incf i)))))
    (nreverse atoms)))

;; ---- the name table ----------------------------------------------------
(cl-defstruct (ridgun-scan--table (:constructor ridgun-scan--make-table))
  (by-key (make-hash-table :test 'equal))
  (runs (make-hash-table :test 'equal))
  (types (make-hash-table :test 'equal))
  (modules (make-hash-table :test 'equal)))
;; entry: (ITEMS . KIND); item: (w . "text") | (s . "text") | (slot)

(defun ridgun-scan--add-entry (tb items kind)
  (let ((idx (cl-position-if (lambda (x) (not (eq (car x) 'slot))) items)))
    (when idx
      (let ((key (format "%d|%d|%s" (length items) idx (cdr (nth idx items)))))
        (puthash key (append (gethash key (ridgun-scan--table-by-key tb)) (list (cons items kind)))
                 (ridgun-scan--table-by-key tb)))))
  (let ((cls (cond ((eq kind 'op) 'operator) ((eq kind 'builtin) 'builtin) (t 'function)))
        (run nil))
    (cl-flet ((flush ()
                (when run
                  (let* ((words (nreverse run))
                         (l (gethash (car words) (ridgun-scan--table-runs tb)))
                         (same (cl-find words l :key #'car :test #'equal)))
                    (cond ((null same)
                           (puthash (car words) (append l (list (cons words cls))) (ridgun-scan--table-runs tb)))
                          ((eq (cdr same) 'builtin) (setcdr same cls)))))
                (setq run nil)))
      (dolist (x items)
        (if (eq (car x) 'w) (push (cdr x) run) (flush)))
      (flush))))

(defun ridgun-scan--make ()
  (let ((tb (ridgun-scan--make-table)))
    (dolist (p ridgun-scan--prims) (puthash p t (ridgun-scan--table-types tb)))
    (dolist (b ridgun-scan--builtins)
      (ridgun-scan--add-entry tb (mapcar (lambda (w) (cons 'w w)) (split-string b "_")) 'builtin))
    (ridgun-scan--add-entry tb '((w . "receive") (w . "from")) 'builtin)
    (ridgun-scan--add-entry tb '((w . "try") (w . "receive") (w . "from")) 'builtin)
    tb))

(defun ridgun-scan--finish (tb)
  (maphash (lambda (k l)
             (puthash k (sort (copy-sequence l) (lambda (a b) (> (length (car a)) (length (car b)))))
                      (ridgun-scan--table-runs tb)))
           (ridgun-scan--table-runs tb)))

(defun ridgun-scan--match-clause (tb atoms)
  (let ((best nil) (n (length atoms)))
    (cl-loop for a in atoms for i from 0
             unless (eq (car a) 'slot)
             do (dolist (e (gethash (format "%d|%d|%s" n i (cadr a)) (ridgun-scan--table-by-key tb)))
                  (let ((ok t) (fixed 0))
                    (cl-loop for it in (car e) for at in atoms while ok
                             do (unless (eq (car it) 'slot)
                                  (cl-incf fixed)
                                  (setq ok (or (and (eq (car it) 'w) (eq (car at) 'word) (string= (cadr at) (cdr it)))
                                               (and (eq (car it) 's) (eq (car at) 'sym) (string= (cadr at) (cdr it)))))))
                    (when (and ok (or (null best) (> fixed (car best))
                                      (and (= fixed (car best)) (not (eq (cdr e) 'builtin)) (eq (cddr best) 'builtin))))
                      (setq best (cons fixed e))))))
    (and best (cdr best))))

;; signature: (ITEMS KIND ATOMS)
(cl-defun ridgun-scan--read-signature (toks)
  (when (and toks (= (ridgun-scan--col (car toks)) 0))
    (let* ((v (vconcat toks)) (from 0) decl (t0 (aref v 0)))
      (cond
       ((and (eq (ridgun-scan--kind t0) 'word) (member (ridgun-scan--text t0) ridgun-scan--sig-decl)
             (> (length v) 1) (string= (ridgun-scan--text (aref v 1)) "::"))
        (setq decl (ridgun-scan--text t0) from 2))
       ((and (eq (ridgun-scan--kind t0) 'word) (member (ridgun-scan--text t0) ridgun-scan--decl))
        (cl-return-from ridgun-scan--read-signature nil)))
      (let ((d 0) (arrow -1) (i from))
        (catch 'stop
          (while (< i (length v))
            (let* ((tk (aref v i)) (k (ridgun-scan--kind tk)))
              (cond ((eq k 'comment) (throw 'stop nil))
                    ((eq k 'open) (cl-incf d))
                    ((eq k 'close) (cl-decf d))
                    ((and (= d 0) (eq k 'sym))
                     (cond ((string= (ridgun-scan--text tk) "=>") (setq arrow i) (throw 'stop nil))
                           ((member (ridgun-scan--text tk) '("=" "|"))
                            (cl-return-from ridgun-scan--read-signature nil)))))
              (cl-incf i))))
        (when (or (< arrow 0) (and (= arrow from) (null decl)))
          (cl-return-from ridgun-scan--read-signature nil))
        (let ((atoms (ridgun-scan--atoms (cl-coerce (cl-subseq v from arrow) 'list))))
          (when (or (null atoms)
                    (and (null decl) (not (cl-some (lambda (a) (memq (car a) '(word sym))) atoms))))
            (cl-return-from ridgun-scan--read-signature nil))
          (let* ((items (mapcar (lambda (a) (pcase (car a) ('word (cons 'w (cadr a))) ('sym (cons 's (cadr a))) (_ (list 'slot)))) atoms))
                 (kind (cond ((equal decl "op") 'op) (decl 'fn)
                             (t (let ((k 0))
                                  (while (and (< k (length items)) (eq (car (nth k items)) 'w)) (cl-incf k))
                                  (if (and (> k 0) (cl-every (lambda (x) (eq (car x) 'slot)) (nthcdr k items))) 'fn 'op))))))
            (list items kind atoms)))))))

(defun ridgun-scan--collect (lines tb)
  (dolist (toks lines)
    (let ((t0 (car toks)))
      (when (and t0 (= (ridgun-scan--col t0) 0))
        (let ((txt (ridgun-scan--text t0)) (kind (ridgun-scan--kind t0)))
          (cond
           ((and (eq kind 'word) (member txt '("type" "opaque" "expand")))
            (let ((nm (cl-find-if (lambda (x) (eq (ridgun-scan--kind x) 'up)) (cdr toks))))
              (when (and nm (not (string= txt "expand")))
                (puthash (ridgun-scan--text nm) t (ridgun-scan--table-types tb)))))
           ((and (eq kind 'word) (member txt '("import" "module")))
            (dolist (x (cdr toks))
              (when (memq (ridgun-scan--kind x) '(word up))
                (puthash (ridgun-scan--text x) t (ridgun-scan--table-modules tb)))))
           (t (let ((sig (ridgun-scan--read-signature toks)))
                (when sig (ridgun-scan--add-entry tb (car sig) (cadr sig)))))))))))

;; ---- classification ----------------------------------------------------
(defun ridgun-scan--up-class (tk tb)
  (let ((s (ridgun-scan--text tk)))
    (cond ((member s '("True" "False")) 'constant)
          ((= (length s) 1) 'typevar)
          ((gethash s (ridgun-scan--table-types tb)) 'type)
          (t 'constructor))))

(defun ridgun-scan--top-equals (toks)
  (let ((d 0) (i 0) (r nil))
    (catch 'stop
      (dolist (tk toks)
        (let ((k (ridgun-scan--kind tk)))
          (cond ((eq k 'comment) (throw 'stop nil))
                ((eq k 'open) (cl-incf d))
                ((eq k 'close) (cl-decf d))
                ((and (= d 0) (eq k 'sym) (string= (ridgun-scan--text tk) "=")) (setq r i) (throw 'stop nil))))
        (cl-incf i)))
    r))

(defun ridgun-scan--classify-code (toks tb params)
  "TOKS is a list; PARAMS a hash table (words that are variables here)."
  (let ((v (vconcat toks)) (stack nil))
    ;; lambda parameters
    (dotimes (i (length v))
      (let* ((tk (aref v i)) (k (ridgun-scan--kind tk)))
        (cond ((eq k 'open) (push i stack))
              ((eq k 'close) (pop stack))
              ((and (eq k 'sym) (string= (ridgun-scan--text tk) "=>") stack)
               (cl-loop for j from (1+ (car stack)) below i
                        do (let ((x (aref v j)))
                             (when (and (eq (ridgun-scan--kind x) 'word) (not (ridgun-scan--cls x)))
                               (ridgun-scan--set-cls x 'variable)
                               (puthash (ridgun-scan--text x) t params))))))))
    (let ((i 0) (n (length v)))
      (while (< i n)
        (let* ((tk (aref v i)) (k (ridgun-scan--kind tk)))
          (cond
           ((ridgun-scan--cls tk) (cl-incf i))
           ((eq k 'word)
            (let ((j i) run)
              (while (and (< j n) (eq (ridgun-scan--kind (aref v j)) 'word) (not (ridgun-scan--cls (aref v j))))
                (push (ridgun-scan--text (aref v j)) run) (cl-incf j))
              (setq run (vconcat (nreverse run)))
              (let ((q 0))
                (while (< q (length run))
                  (let ((hit nil))
                    (dolist (c (gethash (aref run q) (ridgun-scan--table-runs tb)))
                      (when (and (null hit) (<= (+ q (length (car c))) (length run))
                                 (cl-loop for w in (car c) for r from 0 always (string= (aref run (+ q r)) w)))
                        (setq hit c)))
                    (when (and hit (= (length (car hit)) 1) (gethash (aref run q) params)) (setq hit nil))
                    (if hit
                        (progn (dotimes (r (length (car hit))) (ridgun-scan--set-cls (aref v (+ i q r)) (cdr hit)))
                               (cl-incf q (length (car hit))))
                      (let ((w (aref run q)))
                        (ridgun-scan--set-cls (aref v (+ i q))
                                              (cond ((member w ridgun-scan--opwords) 'opword)
                                                    ((member w ridgun-scan--keywords) 'keyword)
                                                    (t 'variable))))
                      (cl-incf q)))))
              (setq i j)))
           (t
            (cond ((eq k 'up) (ridgun-scan--set-cls tk (ridgun-scan--up-class tk tb)))
                  ((eq k 'qual) (ridgun-scan--set-cls tk (if (gethash (ridgun-scan--text tk) (ridgun-scan--table-modules tb)) 'module 'variable)))
                  ((eq k 'sym) (ridgun-scan--set-cls tk (if (member (ridgun-scan--text tk) '("=>" "->" "::" "=" "|" "||" "|." "||." "...")) 'punct 'opsym))))
            (cl-incf i))))))))

(defun ridgun-scan--def-class (kind) (cond ((eq kind 'op) 'operator-def) ((eq kind 'builtin) 'builtin) (t 'function-def)))

(defun ridgun-scan--run (lines tb)
  (let ((params (make-hash-table :test 'equal)) (clause-max 7) (empty (make-hash-table :test 'equal)))
    (dolist (toks lines)
      (let ((code (cl-remove-if (lambda (x) (eq (ridgun-scan--kind x) 'comment)) toks)))
        (when code
          (let* ((t0 (car code)) (first-col (ridgun-scan--col t0)))
            (cond
             ;; declarations at column 0
             ((and (= first-col 0) (eq (ridgun-scan--kind t0) 'word) (member (ridgun-scan--text t0) ridgun-scan--decl))
              (clrhash params)
              (let ((sig (ridgun-scan--read-signature code)))
                (when (member (ridgun-scan--text t0) ridgun-scan--sig-decl) (setq clause-max 7))
                (cond
                 (sig
                  (dolist (a (nth 2 sig))
                    (cond ((eq (car a) 'word) (ridgun-scan--set-cls (car (nth 2 a)) (if (eq (cadr sig) 'op) 'operator-def 'function-def)))
                          ((eq (car a) 'sym) (ridgun-scan--set-cls (car (nth 2 a)) 'operator-def))))
                  (ridgun-scan--set-cls t0 'keyword)
                  (when (and (cdr code) (string= (ridgun-scan--text (cadr code)) "::")) (ridgun-scan--set-cls (cadr code) 'punct))
                  (ridgun-scan--classify-code code tb empty))
                 (t
                  (ridgun-scan--set-cls t0 'keyword)
                  (when (member (ridgun-scan--text t0) '("import" "module"))
                    (dolist (x (cdr code))
                      (cond ((and (eq (ridgun-scan--kind x) 'word) (not (string= (ridgun-scan--text x) "as"))) (ridgun-scan--set-cls x 'module))
                            ((eq (ridgun-scan--kind x) 'up) (ridgun-scan--set-cls x 'module)))))
                  (when (member (ridgun-scan--text t0) '("type" "opaque" "expand"))
                    (let ((u (cl-find-if (lambda (x) (eq (ridgun-scan--kind x) 'up)) code)))
                      (when (and u (not (ridgun-scan--cls u))) (ridgun-scan--set-cls u 'type))))
                  (ridgun-scan--classify-code code tb empty)))))
             (t
              (let ((psig (ridgun-scan--read-signature code)))
                (if psig
                    (progn
                      (clrhash params) (setq clause-max 1)
                      (dolist (a (nth 2 psig))
                        (cond ((eq (car a) 'word) (ridgun-scan--set-cls (car (nth 2 a)) (if (eq (cadr psig) 'op) 'operator-def 'function-def)))
                              ((eq (car a) 'sym) (ridgun-scan--set-cls (car (nth 2 a)) 'operator-def))))
                      (ridgun-scan--classify-code code tb empty))
                  (let* ((guard (and (eq (ridgun-scan--kind t0) 'sym) (member (ridgun-scan--text t0) '("|" "||" "|." "||."))))
                         (eq (if guard nil (ridgun-scan--top-equals code))))
                    (if eq
                        (let* ((lhs (cl-subseq code 0 eq))
                               (is-clause (<= first-col clause-max))
                               (atoms (ridgun-scan--atoms lhs))
                               (e (and is-clause (ridgun-scan--match-clause tb atoms))))
                          (when is-clause (clrhash params))
                          (when e
                            (cl-loop for it in (car e) for a in atoms
                                     do (unless (eq (car it) 'slot)
                                          (ridgun-scan--set-cls (car (nth 2 a)) (ridgun-scan--def-class (cdr e))))))
                          (dolist (tk lhs)
                            (when (and (eq (ridgun-scan--kind tk) 'word) (not (ridgun-scan--cls tk)))
                              (if (string= (ridgun-scan--text tk) "mut")
                                  (ridgun-scan--set-cls tk 'keyword)
                                (ridgun-scan--set-cls tk 'variable)
                                (puthash (ridgun-scan--text tk) t params))))
                          (ridgun-scan--classify-code lhs tb empty)
                          (ridgun-scan--classify-code (nthcdr eq code) tb params))
                      (ridgun-scan--classify-code code tb params)))))))))))))

(defun ridgun-scan-make-table (names-text &optional extra-sources per-line)
  "The name table of NAMES-TEXT and of EXTRA-SOURCES (the files it imports, the prelude).
With PER-LINE, NAMES-TEXT is a list of lines taken out of a file (the lines at column 0 that are
not inside a string): each is read alone."
  (let ((tb (ridgun-scan--make)))
    (dolist (s extra-sources) (ridgun-scan--collect (ridgun-scan--lex s) tb))
    (if per-line
        (dolist (l (split-string names-text "\n")) (ridgun-scan--collect (ridgun-scan--lex l) tb))
      (ridgun-scan--collect (ridgun-scan--lex names-text) tb))
    (ridgun-scan--finish tb)
    tb))

(defun ridgun-scan-with-table (text tb)
  "List of (LINE COL LEN CLASS) for the tokens of TEXT that have a class, names from TB."
  (let* ((lines (ridgun-scan--lex text)) res (ln 0))
    (ridgun-scan--mark-comments lines)
    (ridgun-scan--run lines tb)
    (dolist (toks lines)
      (dolist (tk toks)
        (when (ridgun-scan--cls tk)
          (push (list ln (ridgun-scan--col tk) (ridgun-scan--len tk) (ridgun-scan--cls tk)) res)))
      (cl-incf ln))
    (sort (nreverse res) (lambda (a b) (or (< (car a) (car b)) (and (= (car a) (car b)) (< (cadr a) (cadr b))))))))

(defun ridgun-scan-string (text &optional extra-sources)
  "List of (LINE COL LEN CLASS) for the tokens of TEXT that have a class."
  (ridgun-scan-with-table text (ridgun-scan-make-table text extra-sources)))

(provide 'ridgun-scan)
;;; ridgun-scan.el ends here
