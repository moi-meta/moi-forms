(import (chezscheme) (moi test) (prefix (moi-forms) f:))

(test "Declarative validation preserves field order, hygiene and single evaluation"
  (define log '())
  (define (note key value) (set! log (cons key log)) value)
  (let ([tmp ""] [errors (f:required 'missing)] [rest "long"])
    (expect (f:validate-fields
              [name (note 'value tmp) (note 'rule errors)]
              [code (note 'code rest) (f:max-length 2 'long)])
            => (f:errors (list (list 'name tmp errors) (list 'code rest (f:max-length 2 'long)))))
    (expect (reverse log) => '(value rule code)))
  (for-each (lambda (bad)
              (expect-raises syntax-violation? (expand bad (environment '(chezscheme) '(moi-forms)))))
    '((validate-fields) (validate-fields [name "empty"])
      (validate-fields [1 value rule]) (validate-fields [a x r] [a y r]))))

(test "Validation, whitespace and submission"
  (define short (f:max-length 3 'long))
  (define required (f:required 'empty))
  (expect (eq? (f:validate "    " required short) 'empty))
  (expect (not (f:validate "    " (f:optional short))))
  (expect (f:errors (list (list 'a "abc" short) (list 'b "" required))) => '((b . empty)))
  (expect (f:trim "  نام  ") => "نام")
  (expect (f:dirty? "a" "aa"))
  (expect (= 1 (f:submit '() (lambda () 1) (lambda (e) 2))))
  (expect (= 2 (f:submit (list (list 'a "" required)) (lambda () 1) (lambda (e) 2)))))
