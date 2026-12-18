(import (chezscheme) (moi test) (prefix (moi-forms) f:))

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
