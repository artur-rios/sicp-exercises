#lang racket/base
;; The Scheme part of the `lint` check (ci/lint.sh runs it): reads every file named on the command line with Racket's
;; reader, form by form, without expanding or running any of it, and fails naming each file whose text is not a
;; sequence of well-formed forms (an unbalanced parenthesis, a stray `)`, an unterminated string or comment).
;;   racket ci/read-sources.rkt chapter-1/*.rkt
;;
;; A file's `#lang` line names the reader of its module. The exercises' `#lang sicp` reads with Racket's default reader
;; (the sicp package adds bindings, not syntax), so the line is skipped and the rest read with that reader: the check
;; needs no package installed, only racket/base.
(define (read-forms path)
  (call-with-input-file path
    (lambda (in)
      (port-count-lines! in)
      (regexp-try-match #px"^#lang[^\n]*" in)
      (let loop ([forms 0])
        (if (eof-object? (read-syntax path in))
            forms
            (loop (add1 forms)))))))

(define failed
  (for/fold ([failed 0]) ([path (in-vector (current-command-line-arguments))])
    (with-handlers ([exn:fail:read? (lambda (e)
                                      (eprintf "~a\n" (exn-message e)) ; it starts with path:line:column
                                      (add1 failed))])
      (printf "~a: ~a forms\n" path (read-forms path))
      failed)))

(exit (if (zero? failed) 0 1))
