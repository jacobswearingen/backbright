(import scheme)
(import (chicken base))
(import (chicken format))
(import (chicken process-context))
(import matchable)

(define BRIGHTNESS_FILE "/sys/class/backlight/intel_backlight/brightness")
(define MAX_BRIGHTNESS_FILE "/sys/class/backlight/intel_backlight/max_brightness")
;(define MAX_BRIGHTNESS_FILE "max_brightness")
;(define BRIGHTNESS_FILE     "brightness")

(define max-brightness
  (call-with-input-file MAX_BRIGHTNESS_FILE read))

(define min-brightness (quotient max-brightness 100))

(define current-brightness
  (call-with-input-file BRIGHTNESS_FILE read))

(define (write-brightness val)
  (call-with-output-file BRIGHTNESS_FILE
                         (lambda (out)
                           (fprintf out "~a\n" val))))

(define args (command-line-arguments))

(match args
       [("inc")
        (write-brightness (min max-brightness 
                               (max min-brightness 
                                    (* current-brightness 2))))]
       [("dec")
        (write-brightness (if (<= current-brightness min-brightness)
                            0
                            (max min-brightness
                                 (quotient current-brightness 2))))]
       [("set" value)
        (let ((amount (string->number value)))
          (cond
            [(not (and amount (exact-integer? amount))) 
             (error 'brightness "expected an integer, got: ~a" value)]
            [(not (and (<= amount 100) (>= amount 0))) 
             (error 'brightness "expected a value between 0 and 100, got: ~a" amount)]
            [else 
              (write-brightness (ceiling (* max-brightness (/ amount 100))))]))]
       [_ (error 'brightness "operation must be inc, dec, or set")])
