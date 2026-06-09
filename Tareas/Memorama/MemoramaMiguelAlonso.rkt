#lang racket
( require graphics/graphics )
( require racket/gui/base )
( open-graphics )

( define memorama ( open-viewport "Memorama" 1000 600 ) )


;  FILA 1 (Y = 100, X va cambiando) 
((draw-rectangle memorama) (make-posn 100 100) 100 100 "black")
((draw-rectangle memorama) (make-posn 200 100) 100 100 "black")
((draw-rectangle memorama) (make-posn 300 100) 100 100 "black")
((draw-rectangle memorama) (make-posn 400 100) 100 100 "black")

;  FILA 2 (Y = 200, X va cambiando) 
((draw-rectangle memorama) (make-posn 100 200) 100 100 "black")
((draw-rectangle memorama) (make-posn 200 200) 100 100 "black")
((draw-rectangle memorama) (make-posn 300 200) 100 100 "black")
((draw-rectangle memorama) (make-posn 400 200) 100 100 "black")

;  FILA 3 (Y = 300, X va cambiando)
((draw-rectangle memorama) (make-posn 100 300) 100 100 "black")
((draw-rectangle memorama) (make-posn 200 300) 100 100 "black")
((draw-rectangle memorama) (make-posn 300 300) 100 100 "black")
((draw-rectangle memorama) (make-posn 400 300) 100 100 "black")

;  FILA 4 (Y = 400, X va cambiando)
((draw-rectangle memorama) (make-posn 100 400) 100 100 "black")
((draw-rectangle memorama) (make-posn 200 400) 100 100 "black")
((draw-rectangle memorama) (make-posn 300 400) 100 100 "black")
((draw-rectangle memorama) (make-posn 400 400) 100 100 "black")

( ( draw-solid-rectangle memorama ) ( make-posn 100 10 ) 400 80 "black" )
( ( draw-string memorama ) ( make-posn 200 60 ) "JUEGO CONCÉNTRESE" "white" ) 


; En este juego tenemos 16 cartas. En lugar de hablar de coordenadas
; complejas todo el tiempo, le asignamos un número de posición a cada
; carta, empezando desde el 0 hasta el 15. 
; A ese número de posición lo llamamos "índice". 
; Ejemplo: El índice 0 es la primera carta arriba a la izquierda.

; FUNCIÓN: dibujar-carta-tapada
; Se encarga de poner la imagen de "TAPADA.jpg" en la pantalla.
; PARÁMETROS:
; - ventana: Es el lienzo donde estamos dibujando (nuestro 'memorama').
; - indice: El número de la casilla (0 al 15) donde debe ir la imagen.
; Función para dibujar una carta boca abajo
(define (dibujar-carta-tapada ventana indice)
  (begin
    ; Usamos el "índice" (posición del 0 al 15) para saber matemáticamente 
    ; dónde poner la imagen de 85x85 centrada con el margen de + 7
    ((draw-pixmap ventana) 
     "TAPADA.jpg" 
     (make-posn (+ 100 (* (remainder indice 4) 100) 7) (+ 100 (* (quotient indice 4) 100) 7)))
  )
)
; FUNCIÓN: dibujar-carta-volteada
; Se encarga de poner la imagen del animalito en la pantalla.
; PARÁMETROS:
; - ventana: Es el lienzo donde estamos dibujando.
; - indice: El número de la casilla (0 al 15) donde debe ir la imagen.
; - letra: Un texto ("A", "B", "C"...) que representa qué animalito es.
;          La función le agrega ".png" para saber qué archivo cargar.

; Función para dibujar la carta volteada 
(define (dibujar-carta-volteada ventana indice letra)
  (begin
    ; Nuevamente usamos el "índice" para saber la posición exacta de la carta
    ; Une la letra con .png y la dibuja centrada con el + 7
    ((draw-pixmap ventana) 
     (string-append letra ".png") 
     (make-posn (+ 100 (* (remainder indice 4) 100) 7) (+ 100 (* (quotient indice 4) 100) 7)))
  )
)

; Dibujamos las 16 cartas tapadas usando su índice (del 0 al 15)
(dibujar-carta-tapada memorama 0)
(dibujar-carta-tapada memorama 1)
(dibujar-carta-tapada memorama 2)
(dibujar-carta-tapada memorama 3)
(dibujar-carta-tapada memorama 4)
(dibujar-carta-tapada memorama 5)
(dibujar-carta-tapada memorama 6)
(dibujar-carta-tapada memorama 7)
(dibujar-carta-tapada memorama 8)
(dibujar-carta-tapada memorama 9)
(dibujar-carta-tapada memorama 10)
(dibujar-carta-tapada memorama 11)
(dibujar-carta-tapada memorama 12)
(dibujar-carta-tapada memorama 13)
(dibujar-carta-tapada memorama 14)
(dibujar-carta-tapada memorama 15)

; FUNCIÓN: marcador
; Dibuja en la pantalla de quién es el turno y cuántos puntos tienen.
; PARÁMETROS:
; - ventana: El lienzo de dibujo.
; - turno: Número (1 o 2) que indica qué jugador está jugando ahora.
; - puntos-j1: La cantidad de parejas encontradas por el Jugador 1.
; - puntos-j2: La cantidad de parejas encontradas por el Jugador 2.

( define ( marcador ventana turno puntos-j1 puntos-j2 )
   ( begin
      ( ( draw-solid-rectangle ventana ) ( make-posn 520 100 ) 400 80 "black" )
      ( ( draw-string ventana ) ( make-posn 550 120 )
                                ( string-append "Turno jugador " ( number->string turno ) ) "white" )
      ( ( draw-string ventana ) ( make-posn 550 170 )
                                ( string-append "Puntos jugador 1: " ( number->string puntos-j1 ) "     |     Puntos jugador 2: "( number->string puntos-j2 )) "white" )
   )
)
; FUNCIÓN: dibujar-mensaje
; Pone un texto de ayuda o aviso (ej. "¡Hiciste pareja!") en pantalla.
; PARÁMETROS:
; - ventana: El lienzo de dibujo.
; - texto: La frase entre comillas que queremos mostrar al jugador.

(define (dibujar-mensaje ventana texto)
  (begin
    ; Dibujamos un rectángulo negro en la zona de mensajes para limpiar el anterior
    ((draw-solid-rectangle ventana) (make-posn 520 220) 450 50 "black")
    ; Dibujamos el nuevo texto
    ((draw-string ventana) (make-posn 550 250) texto "yellow")
  )
)

( define radar "0000000000000000" )

; FUNCIÓN: change
; Sirve para reemplazar una letra dentro de una cadena de texto larga.
; La usamos para actualizar el "radar" cuando se voltea una carta.
; PARÁMETROS:
; - radar-actual: El texto que tenemos actualmente (ej. "0000...").
; - posicion: El número de la letra (índice) que queremos cambiar.
; - nuevo-valor: Lo que queremos poner en esa posición (ej. "A").

( define ( change radar-actual posicion  nuevo-valor )
   ( string-append
     ( substring radar-actual 0 posicion  )
     nuevo-valor
     ( substring radar-actual ( + posicion 1 ) )
  )
)

; FUNCIÓN: esperar-clic 
; Pausa el juego hasta que alguien haga clic.

; PARÁMETROS:
; - radar-actual: Texto que sabe qué cartas se ven en pantalla (los 0s son cartas tapadas).
; - tablero-oculto: Las respuestas secretas (ej. "BCAADD...").
; - indice-carta-1: La posición (0-15) de la primera carta que volteó el jugador en su turno. Vale -1 si aún no ha tocado nada.
; - turno: El jugador actual (1 o 2).
; - j1: Puntos del Jugador 1.
; - j2: Puntos del Jugador 2.

( define ( esperar-clic radar-actual tablero-oculto indice-carta-1 turno j1 j2 )
   ( begin
      ; Siempre actualizamos el marcador primero
      ( marcador memorama turno j1 j2 )
      
      ;  Preguntamos si ya se encontraron las 8 parejas
      ( if ( = ( + j1 j2 ) 8 )
           
           ; SI VERDADERO (Ya sumaron 8 puntos): Llamamos a la función final
           ( determinar-ganador j1 j2 )
           
           ; SI FALSO (Aún faltan parejas): Seguimos jugando y esperamos el clic
           ( procesar-coordenadas radar-actual tablero-oculto indice-carta-1 ( mouse-click-posn ( get-mouse-click memorama ) ) turno j1 j2 )
      )
   )
)
; FUNCIÓN: procesar-coordenadas
; Transforma el clic del mouse (coordenadas X, Y) en un número de
; casilla (0 al 15) para que el juego sepa qué carta se tocó.
; PARÁMETROS:
; - radar-actual, tablero-oculto, indice-carta-1, turno, j1, j2: Vienen de esperar-clic.
; - posicion: Contiene la coordenada X e Y exacta donde el jugador hizo el clic.

( define ( procesar-coordenadas radar-actual tablero-oculto indice-carta-1 posicion turno j1 j2 )
   ( if ( and ( >= ( posn-x posicion ) 100 )
              ( <  ( posn-x posicion ) 500 )
              ( >= ( posn-y posicion ) 100 )
              ( <  ( posn-y posicion ) 500 ) )
        
        ; Aquí convertimos el clic del mouse en un "índice" del 0 al 15
        ( revisar-jugada radar-actual tablero-oculto indice-carta-1 
           ( + ( * ( - ( quotient ( posn-y posicion ) 100 ) 1 ) 4 )
               ( - ( quotient ( posn-x posicion ) 100 ) 1 )
           )
           turno j1 j2
        )
        
        ( esperar-clic radar-actual tablero-oculto indice-carta-1 turno j1 j2 )
   )
)

; FUNCIÓN: revisar-jugada (LA LÓGICA DEL JUEGO)
; Decide qué pasa cuando tocas una carta: si es la primera, si es 
; la segunda, si es pareja, o si te equivocaste y hay que taparlas.
; PARÁMETROS:
; - radar-actual, tablero-oculto, indice-carta-1, turno, j1, j2: Vienen arrastrados del ciclo principal.
; - indice-tocado: Es el número de casilla (0-15) que el jugador acaba de tocar con el clic.

( define ( revisar-jugada radar-actual tablero-oculto indice-carta-1 indice-tocado turno j1 j2 )
   ( if ( string=? "0" ( substring radar-actual indice-tocado ( + indice-tocado 1 ) ) )
                          
   ( if ( = indice-carta-1 -1 )
        ( begin
           ( dibujar-mensaje memorama "Volteaste tu PRIMERA carta. ¡Toca otra!" )
           ( dibujar-carta-volteada memorama indice-tocado ( substring tablero-oculto indice-tocado ( + indice-tocado 1 ) ) )
           ( esperar-clic (change radar-actual indice-tocado ( substring tablero-oculto indice-tocado (+ indice-tocado 1)))
                          tablero-oculto indice-tocado turno j1 j2 )
        )
        (if (= indice-carta-1 indice-tocado)
            (begin
              ( dibujar-mensaje memorama "¡No puedes tocar la misma carta! Toca otra.")
              ( esperar-clic radar-actual tablero-oculto indice-carta-1 turno j1 j2 )
            )
            
            ( begin
               ( dibujar-mensaje memorama "Volteaste tu SEGUNDA carta..." )
               ( dibujar-carta-volteada memorama indice-tocado ( substring tablero-oculto indice-tocado ( + indice-tocado 1 ) ) )
               ( sleep/yield 1) 
               
               ( if ( string=? ( substring tablero-oculto indice-carta-1 ( + indice-carta-1 1 ) )
                               ( substring tablero-oculto indice-tocado ( + indice-tocado 1 ) )
                    )
                ; Si son iguales (PAREJA)
                ( begin         
                   ( dibujar-mensaje memorama "¡HICISTE PAREJA! Seleccione una casilla." )
                   ( if ( = turno 1 )
                        ( esperar-clic ( change radar-actual indice-tocado ( substring tablero-oculto indice-tocado ( + indice-tocado 1 ) ) )
                           tablero-oculto -1 1 ( + j1 1 ) j2 )
                        ( esperar-clic ( change radar-actual indice-tocado ( substring tablero-oculto indice-tocado ( + indice-tocado 1 ) ) )
                           tablero-oculto -1 2 j1 ( + j2 1 ) )
                   )
                )
                ; Si son diferentes
                ( begin
                   ( dibujar-mensaje memorama "Diferentes. Cambio de turno. Seleccione una casilla." )
                   ; AQUÍ VOLVEMOS A TAPAR LAS CARTAS CON LA IMAGEN
                   ( dibujar-carta-tapada memorama indice-carta-1 )
                   ( dibujar-carta-tapada memorama indice-tocado )
                   ( if (= turno 1)
                        ( esperar-clic ( change radar-actual indice-carta-1 "0") tablero-oculto -1 2 j1 j2)
                        ( esperar-clic ( change radar-actual indice-carta-1 "0") tablero-oculto -1 1 j1 j2)
                   )
                )
               )
            )
        )
   )
   (begin
     ( dibujar-mensaje memorama "Esa ya está volteada. ¡Toca otra casilla!")
     (esperar-clic radar-actual tablero-oculto indice-carta-1 turno j1 j2 )
   )
   )
)

; FUNCIÓN: determinar-ganador
; Se llama cuando ya se encontraron las 8 parejas para acabar el juego.
; PARÁMETROS:
; - j1: Puntos finales del jugador 1.
; - j2: Puntos finales del jugador 2.

( define ( determinar-ganador j1 j2)
  ( if ( > j1 j2)
      ( dibujar-mensaje memorama "¡FIN DEL JUEGO! GANÓ EL JUGADOR 1")
      ( if ( < j1 j2)
          ( dibujar-mensaje memorama "¡FIN DEL JUEGO! GANÓ EL JUGADOR 2")
          ( dibujar-mensaje memorama "¡EMPATE TÉCNICO! BIEN JUGADO")
      )
  )
)

; FUNCIÓN: revolver-fichas
; Es el motor que desordena las cartas al inicio del juego.
; PARÁMETROS:
; - letras-disponibles: Un texto con las letras que faltan por acomodar en el tablero (Ej. "AABBCCDDEEFFGGHH").

(define (revolver-fichas letras-disponibles)
  (if (= (string-length letras-disponibles) 0)
      "" 
      (sacar-ficha-al-azar letras-disponibles (random (string-length letras-disponibles)))
  )
)

; FUNCIÓN: sacar-ficha-al-azar (AYUDANTE DE REVOLVER)
; Escoge una letra al azar del montón y la pone en el tablero.

; PARÁMETROS:
; - letras-disponibles: Las letras que aún faltan por acomodar.
; - numero-elegido: Un número al azar que nos dice qué letra del montón vamos a sacar en esta vuelta.

(define (sacar-ficha-al-azar letras-disponibles numero-elegido)
   (string-append
     ; 1. Saca la letra que está en la posición del "numero-elegido"
     (substring letras-disponibles numero-elegido (+ numero-elegido 1))
     
     ; 2. Vuelve a llamar a revolver, pero mandando las letras que sobraron
     (revolver-fichas
       (string-append
         (substring letras-disponibles 0 numero-elegido)
         (substring letras-disponibles (+ numero-elegido 1))
       )
     )
   )
)

; Mostramos el mensaje inicial invitando al jugador a interactuar
(dibujar-mensaje memorama "¡A jugar! Seleccione una casilla.")

; Arrancamos el ciclo de esperar clics
(esperar-clic "0000000000000000" (revolver-fichas "AABBCCDDEEFFGGHH") -1 1 0 0 )