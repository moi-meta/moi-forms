(library (moi-forms)
  (export trim required max-length satisfies optional
          validate errors dirty? submit validate-fields)
  (import (chezscheme))

  (define (trim s)
    (let loop ([i 0] [j (string-length s)])
      (cond [(= i j) ""]
            [(char-whitespace? (string-ref s i)) (loop (+ i 1) j)]
            [(char-whitespace? (string-ref s (- j 1))) (loop i (- j 1))]
            [else (substring s i j)])))

  (define (satisfies predicate message)
    (lambda (value) (and (not (predicate value)) message)))
  (define (blank? s) (string=? "" (trim s)))
  (define (required message)
    (satisfies (lambda (s) (not (blank? s))) message))
  (define (max-length n message)
    (unless (and (fixnum? n) (>= n 0))
      (assertion-violation 'max-length "expected a nonnegative length" n))
    (satisfies (lambda (s) (<= (string-length s) n)) message))
  (define (optional rule) (lambda (s) (and (not (blank? s)) (rule s))))
  (define (validate value . rules)
    (exists (lambda (rule) (rule value)) rules))
  ;; Preserve declaration order even when evaluating a value or rule
  ;; has an effect. Generated temporaries cannot shadow user bindings.
  (define-syntax validate-fields
    (lambda (form)
      (define (expand fields seen)
        (if (null? fields) #''()
            (syntax-case (car fields) ()
              [(key value rule more ...)
               (identifier? #'key)
               (let ([name (syntax->datum #'key)])
                 (when (memq name seen)
                   (syntax-violation 'validate-fields "duplicate field key" form #'key))
                 (with-syntax ([(tmp ...) (generate-temporaries #'(value rule more ...))]
                               [(expr ...) #'(value rule more ...)]
                               [rest (expand (cdr fields) (cons name seen))])
                   #'(let* ([tmp expr] ...)
                       (cons (list 'key tmp ...) rest))))]
              [_ (syntax-violation 'validate-fields "expected [key value rule ...]" form (car fields))])))
      (syntax-case form ()
        [(_ field more ...)
         (with-syntax ([rows (expand (syntax->list #'(field more ...)) '())]) #'(errors rows))]
        [_ (syntax-violation 'validate-fields "expected at least one field" form)])))
  ;; Each field is a list of key, value and any number of rules.
  (define (errors fields)
    (let loop ([todo fields] [out '()])
      (if (null? todo) (reverse out)
          (let* ([field (car todo)] [msg (apply validate (cdr field))])
            (loop (cdr todo) (if msg (cons (cons (car field) msg) out) out))))))
  (define (dirty? original current) (not (equal? original current)))
  (define (submit fields valid invalid)
    (let ([issues (errors fields)]) (if (null? issues) (valid) (invalid issues)))))
