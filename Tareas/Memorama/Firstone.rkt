#lang racket


(displayln "Este programa recibe un número entero entre 32 y 255 e imprime el caracter ASCII que le corresponde")
(displayln "Salvedad: Este programa funciona para S.O IOSMac y puede funcionar diferente para S.O WINDOWS")
(displayln "Entre un número entre 32 y 255: ")

(define nro (read))

(if (and (>= nro 32) (<= nro 255))
   (printf "El caracter que le corresponde a ~a es el '~a'"
           nro
           (integer->char nro ))
   (displayln "El número no está dentro del rango válido" ) )
