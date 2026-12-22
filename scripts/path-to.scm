;; BFS over explicit inputs from curl-trace-transform to the first package
;; whose name starts with PREFIX; prints the chain of name@version.
(use-modules (guix packages) (srfi srfi-1) (ice-9 match) (ice-9 q)
             (cedb packages variants))

(define prefix (or (getenv "TARGET") "stage0"))

(define (inputs p)
  (filter-map (match-lambda ((_ (? package? d) . _) d) (_ #f))
              (package-direct-inputs p)))

(define (bfs start)
  (let ((seen (make-hash-table)) (q (make-q)))
    (enq! q (list start))
    (let loop ()
      (if (q-empty? q)
          #f
          (let* ((path (deq! q)) (p (car path)))
            (if (and (not (eq? p start))
                     (string-prefix? prefix (package-name p)))
                (reverse path)
                (begin
                  (for-each (lambda (d)
                              (unless (hashq-ref seen d)
                                (hashq-set! seen d #t)
                                (enq! q (cons d path))))
                            (inputs p))
                  (loop))))))))

(define (label p)
  (string-append (package-name p) "@" (package-version p)))

;; With DOT set, print the path as a Graphviz digraph instead of a list.
(define (print-dot path)
  (format #t "digraph \"path to ~a\" {~%" prefix)
  (format #t "  node [shape = box, fontname = sans];~%")
  (for-each (lambda (from to)
              (format #t "  ~s -> ~s;~%" (label from) (label to)))
            (drop-right path 1) (cdr path))
  (format #t "}~%"))

(match (bfs curl-trace-transform)
  (#f (format (current-error-port) "no path to ~a*~%" prefix)
      (exit 1))
  (path (if (getenv "DOT")
            (print-dot path)
            (for-each (lambda (p) (format #t "~a~%" (label p))) path))))
