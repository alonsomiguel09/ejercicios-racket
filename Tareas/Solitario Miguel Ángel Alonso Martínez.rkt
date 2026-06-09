#lang racket
( require graphics/graphics )
( open-graphics )
( define solitario ( open-viewport "solitario" 900 600 ) )

( define ( dibujar-fondo ventana )
   ( ( draw-viewport ventana ) "lightgreen" )
   ( ( draw-solid-rectangle ventana ) ( make-posn 0 0 ) 100 600 "darkgreen" )
   ( ( draw-solid-rectangle ventana ) ( make-posn 800 0 ) 100 600 "darkgreen" )
)

( define ( es-boca-abajo? carta )
   ( if ( or ( string=? carta "" ) ( string=? carta "Vacio" ) ( < ( string-length carta ) 2 ) )
        #f
        ; Evaluación del código ASCII (minúscula) en la posición 1 para determinar visibilidad
        ( char-lower-case? ( string-ref carta 1 ) )
   )
)

( define ( preparar-columna texto )
   ( if ( <= ( string-length texto ) 2 )
        texto 
        ( string-append 
             ( string-downcase ( substring texto 0 ( - ( string-length texto ) 2 ) ) )
             ( substring texto ( - ( string-length texto ) 2 ) )
        )
   )
)

( define ( revelar-tope texto-zona )
   ( if ( or ( string=? texto-zona "Vacio" ) ( = ( string-length texto-zona ) 0 ) )
        "Vacio"
        ( string-append
             ( substring texto-zona 0 ( - ( string-length texto-zona ) 2 ) )
             ( string-upcase ( substring texto-zona ( - ( string-length texto-zona ) 2 ) ) )
        )
   )
)

( define ( obtener-tope pila )
   ( if ( or ( < ( string-length pila ) 2 ) ( string=? pila "Vacio" ) )
        ""
        ( substring pila ( - ( string-length pila ) 2 ) )
   )
)

( define ( leer-hasta-guion texto )
   ( if ( = ( string-length texto ) 0 )
        ""
        ( if ( string=? ( substring texto 0 1 ) "-" ) 
             ""
             ( string-append ( substring texto 0 1 )
                             ( leer-hasta-guion ( substring texto 1 ) )
             )
        )
   )
)

( define ( borrar-hasta-guion texto )
   ( if ( = ( string-length texto ) 0 )
        ""
        ( if ( string=? ( substring texto 0 1 ) "-" )
             ( substring texto 1 )
             ( borrar-hasta-guion ( substring texto 1 ) )
        )
   )
)

( define ( obtener-zona texto numero-zona )
   ( if ( = numero-zona 1 )
        ( leer-hasta-guion texto )
        ( obtener-zona ( borrar-hasta-guion texto ) ( - numero-zona 1 ) )
   )
)

( define ( es-rojo? carta )
   ( if ( or ( string=? ( substring carta 1 2 ) "D" ) ( string=? ( substring carta 1 2 ) "C" ) )
        #t
        #f
   )
)

( define ( color-opuesto? carta1 carta2 )
   ( if ( es-rojo? carta1 )
        ( if ( es-rojo? carta2 )
             #f
             #t
        )
        ( if ( es-rojo? carta2 )
             #t
             #f
        )
   )
)

( define ( valor-numerico carta )
   ( if ( string=? ( substring carta 0 1 ) "A" )
        1
        ( if ( string=? ( substring carta 0 1 ) "2" )
             2
             ( if ( string=? ( substring carta 0 1 ) "3" )
                  3
                  ( if ( string=? ( substring carta 0 1 ) "4" )
                       4
                       ( if ( string=? ( substring carta 0 1 ) "5" )
                            5
                            ( if ( string=? ( substring carta 0 1 ) "6" )
                                 6
                                 ( if ( string=? ( substring carta 0 1 ) "7" )
                                      7
                                      ( if ( string=? ( substring carta 0 1 ) "8" )
                                           8
                                           ( if ( string=? ( substring carta 0 1 ) "9" )
                                                9
                                                ( if ( string=? ( substring carta 0 1 ) "T" )
                                                     10
                                                     ( if ( string=? ( substring carta 0 1 ) "J" )
                                                          11
                                                          ( if ( string=? ( substring carta 0 1 ) "Q" )
                                                               12
                                                               ( if ( string=? ( substring carta 0 1 ) "K" )
                                                                    13
                                                                    ""
                                                               )
                                                          )
                                                     )
                                                )
                                           )
                                      )
                                 )
                            )
                       )
                  )
             )
        )
   )
)

( define ( es-consecutivo? carta-movida carta-destino )
   ( if ( = ( valor-numerico carta-movida )( - ( valor-numerico carta-destino ) 1 ) )
        #t
        #f
   )
)

( define ( movimiento-valido? carta-movida carta-destino )
   ( if ( and ( es-consecutivo? carta-movida carta-destino ) ( color-opuesto? carta-movida carta-destino ) )
        #t
        #f
   )
)

( define ( mismo-palo? carta1 carta2 )
   ( if ( string=? ( substring carta1 1 2 ) "C" )
        #t
        #f
   )
   ; Ajuste simple para validación de palo
   ( if ( string=? ( substring carta1 1 2 ) ( substring carta2 1 2 ) )
        #t
        #f
   )
)

( define ( valido-para-base-vacia? carta )
   ( if ( = ( valor-numerico carta ) 1 )
        #t
        #f
   )
)

( define ( movimiento-base-valido? carta-movida carta-destino )
   ( if ( string=? carta-destino "Vacio" )
        ( if ( valido-para-base-vacia? carta-movida )
             #t
             #f
        )
        ( if ( and ( mismo-palo? carta-movida carta-destino )
                   ( = ( valor-numerico carta-movida ) ( + ( valor-numerico carta-destino ) 1 ) ) )
             #t
             #f
        )
   )
)

( define ( es-secuencia-valida? bloque )
   ( if ( <= ( string-length bloque ) 2 )
        #t
        ( if ( movimiento-valido? ( substring bloque 2 4 ) ( substring bloque 0 2 ) )
             ( es-secuencia-valida? ( substring bloque 2 ) )
             #f
        )
   )
)

( define ( se-puede-pegar? carta-movida carta-destino )
   ( if ( or ( string=? carta-destino "Vacio" ) ( string=? carta-destino "" ) )
        ( if ( string=? ( substring carta-movida 0 1 ) "K" ) #t #f )
        ( movimiento-valido? carta-movida carta-destino )
   )
)

( define ( buscar-bloque pila-origen carta-destino )
   ( if ( or ( string=? pila-origen "Vacio" ) ( <= ( string-length pila-origen ) 1 ) )
        ""
        ( if ( es-boca-abajo? ( substring pila-origen 0 2 ) )
             ( buscar-bloque ( substring pila-origen 2 ) carta-destino )
             ( if ( and ( se-puede-pegar? ( substring pila-origen 0 2 ) carta-destino )
                        ( es-secuencia-valida? pila-origen ) )
                  pila-origen
                  ( buscar-bloque ( substring pila-origen 2 ) carta-destino )
             )
        )
   )
)

; Recibe zona-origen para evitar extraer bloques del Descarte o Bases
( define ( obtener-que-mover zona-origen pila-origen zona-destino carta-destino )
   ( if ( <= zona-origen 6 ) ; Si proviene de Mazo, Descarte o Bases, solo permite la carta superior
        ( obtener-tope pila-origen )
        ( if ( and ( >= zona-destino 7 ) ( <= zona-destino 13 ) )
             ( buscar-bloque pila-origen carta-destino )
             ( obtener-tope pila-origen ) 
        )
   )
)

( define ( quitar-bloque texto-zona bloque )
   ( if ( = ( string-length texto-zona ) ( string-length bloque ) )
        "Vacio"
        ( substring texto-zona 0 ( - ( string-length texto-zona ) ( string-length bloque ) ) )
   )
)
( define ( movimiento-bloque-permitido? zona-destino texto-zona-destino carta-destino bloque-a-mover )
   ( if ( string=? bloque-a-mover "" )
        #f
        ( if ( and ( >= zona-destino 3 ) ( <= zona-destino 6 ) )
             ( if ( = ( string-length bloque-a-mover ) 2 )
                  ( if ( string=? texto-zona-destino "Vacio" )
                       ( movimiento-base-valido? bloque-a-mover "Vacio" )
                       ( movimiento-base-valido? bloque-a-mover carta-destino )
                  )
                  #f
             )
             
             ( if ( and ( >= zona-destino 7 ) ( <= zona-destino 13 ) )
                  ( se-puede-pegar? ( substring bloque-a-mover 0 2 ) carta-destino )
                  #f
             )
        )
   )
)

( define ( obtener-texto-valor carta )
   ( if ( string=? ( substring carta 0 1 ) "T" )
        "10"
        ( substring carta 0 1 )
   )
)

( define ( obtener-simbolo-palo carta )
   ( if ( string=? ( substring carta 1 2 ) "C" )
        "♥"
        ( if ( string=? ( substring carta 1 2 ) "D" )
             "♦"
             ( if ( string=? ( substring carta 1 2 ) "P" )
                  "♠"
                  ( if ( string=? ( substring carta 1 2 ) "T" )
                       "♣"
                       ( substring carta 1 2 )
                  )
             )
        )
   )
)

( define ( formatear-texto-carta carta )
   ( if ( or ( string=? carta "" ) ( string=? carta "Vacio" ) ( < ( string-length carta ) 2 ) )
        ""
        ( string-append ( obtener-texto-valor carta ) ( obtener-simbolo-palo carta ) )
   )
)

( define ( dibujar-carta ventana x y carta )
   ( if ( or ( string=? carta "Vacio" ) ( string=? carta "" ) )
        ( ( draw-rectangle ventana ) ( make-posn x y ) 70 100 "darkgreen" )
        ( if ( es-boca-abajo? carta )
             ( begin
                ( ( draw-solid-rectangle ventana ) ( make-posn x y ) 70 100 "navy" )
                ( ( draw-rectangle ventana ) ( make-posn x y ) 70 100 "black" )
                ( ( draw-solid-rectangle ventana ) ( make-posn (+ x 5) (+ y 5) ) 60 90 "blue" )
             )
             ( begin
                ( ( draw-solid-rectangle ventana ) ( make-posn x y ) 70 100 "white" )
                ( ( draw-rectangle ventana ) ( make-posn x y ) 70 100 "black" )
                ( ( draw-string ventana ) ( make-posn ( + x 15 ) ( + 25 y ) ) 
                    ( formatear-texto-carta carta ) 
                    ( if ( es-rojo? carta ) "red" "black" ) )
             )
        )
   )
)

( define ( dibujar-columna ventana x y texto-pila )
   ( if ( or ( = ( string-length texto-pila ) 0 ) ( string=? texto-pila "Vacio" ) )
        ""
        ( begin
           ( dibujar-carta ventana x y ( substring texto-pila 0 2 ) )
           ( dibujar-columna ventana x ( + 30 y ) ( substring texto-pila 2 ) )
        )
   )
)

( define ( dibujar-descarte ventana x y texto dificultad )
   ( if ( or ( string=? texto "Vacio" ) ( <= ( string-length texto ) 0 ) )
        ( dibujar-carta ventana x y "Vacio" )
        ( if ( = dificultad 1 )
             ( dibujar-carta ventana x y ( substring texto ( - ( string-length texto ) 2 ) ) )
             ; Dificultad 2: Dibujar hasta 3 cartas escalonadas
             ( if ( = ( string-length texto ) 2 )
                  ( dibujar-carta ventana x y texto )
                  ( if ( = ( string-length texto ) 4 )
                       ( begin
                          ( dibujar-carta ventana x y ( substring texto 0 2 ) )
                          ( dibujar-carta ventana (+ x 25) y ( substring texto 2 4 ) )
                       )
                       ( begin
                          ( dibujar-carta ventana x y ( substring texto ( - ( string-length texto ) 6 ) ( - ( string-length texto ) 4 ) ) )
                          ( dibujar-carta ventana (+ x 25) y ( substring texto ( - ( string-length texto ) 4 ) ( - ( string-length texto ) 2 ) ) )
                          ( dibujar-carta ventana (+ x 50) y ( substring texto ( - ( string-length texto ) 2 ) ( string-length texto ) ) )
                       )
                  )
             )
        )
   )
)

( define ( dibujar-tablero ventana estado-juego dificultad )
   ( begin
      ( dibujar-fondo ventana )
      ( dibujar-carta ventana 125 50 
           ( if ( or ( string=? ( obtener-zona estado-juego 1 ) "Vacio" ) 
                     ( = ( string-length ( obtener-zona estado-juego 1 ) ) 0 ) )
                "Vacio"
                "Xx" 
           )
      )
      
      ( dibujar-descarte ventana 220 50 ( obtener-zona estado-juego 2 ) dificultad )
      
     
      ( dibujar-carta ventana 410 50 ( obtener-tope ( obtener-zona estado-juego 3 ) ) )
      ( dibujar-carta ventana 505 50 ( obtener-tope ( obtener-zona estado-juego 4 ) ) )
      ( dibujar-carta ventana 600 50 ( obtener-tope ( obtener-zona estado-juego 5 ) ) )
      ( dibujar-carta ventana 695 50 ( obtener-tope ( obtener-zona estado-juego 6 ) ) )
      
      ( dibujar-columna ventana 125 180 ( obtener-zona estado-juego 7 ) )
      ( dibujar-columna ventana 220 180 ( obtener-zona estado-juego 8 ) )
      ( dibujar-columna ventana 315 180 ( obtener-zona estado-juego 9 ) )
      ( dibujar-columna ventana 410 180 ( obtener-zona estado-juego 10 ) )
      ( dibujar-columna ventana 505 180 ( obtener-zona estado-juego 11 ) )
      ( dibujar-columna ventana 600 180 ( obtener-zona estado-juego 12 ) )
      ( dibujar-columna ventana 695 180 ( obtener-zona estado-juego 13 ) )
   )
)

( define ( detectar-zona x y )
   ( if ( < y 160 )
        ( if ( and ( >= x 125 ) ( <= x 195 ) )
             1
             ( if ( and ( >= x 220 ) ( <= x 340 ) )
                  2
                  ( if ( and ( >= x 410 ) ( <= x 480 ) )
                       3
                       ( if ( and ( >= x 505 ) ( <= x 575 ) )
                            4
                            ( if ( and ( >= x 600 ) ( <= x 670 ) )
                                 5
                                 ( if ( and ( >= x 695 ) ( <= x 765 ) )
                                      6
                                      0
                                 )
                            )
                       )
                  )
             )
        )

        ( if ( and ( >= x 125 ) ( <= x 195 ) )
             7
             ( if ( and ( >= x 220 ) ( <= x 290 ) )
                  8
                  ( if ( and ( >= x 315 ) ( <= x 385 ) )
                       9
                       ( if ( and ( >= x 410 ) ( <= x 480 ) )
                            10
                            ( if ( and ( >= x 505 ) ( <= x 575 ) )
                                 11
                                 ( if ( and ( >= x 600 ) ( <= x 670 ) )
                                      12
                                      ( if ( and ( >= x 695 ) ( <= x 765 ) )
                                           13
                                           0
                                      )
                                 )
                            )
                       )
                  )
             )
        )
   )
)

( define ( procesar-coordenadas clic )
   ( detectar-zona ( posn-x ( mouse-click-posn clic ) )
                   ( posn-y ( mouse-click-posn clic ) ) )
)

( define ( obtener-clic-zona ventana )
   ( procesar-coordenadas ( get-mouse-click ventana ) )
)

( define ( accion-robar-simple estado-juego )
    ( aplicar-movimiento estado-juego 1 2 ( obtener-tope ( obtener-zona estado-juego 1 ) ) )
)

( define ( robar-n-veces estado-juego n )
   ( if ( <= n 0 )
        estado-juego
        ( if ( string=? ( obtener-zona estado-juego 1 ) "Vacio" )
             estado-juego 
             ( robar-n-veces ( accion-robar-simple estado-juego ) ( - n 1 ) )
        )
   )
)

( define ( accion-robar estado-juego dificultad )
   ( if ( or ( string=? ( obtener-zona estado-juego 1 ) "Vacio" ) ( string=? ( obtener-zona estado-juego 1 ) "" ) )
        ( cambiar-zona ( cambiar-zona estado-juego 1 ( obtener-zona estado-juego 2 ) ) 2 "Vacio" )
        ( if ( = dificultad 1 )
             ( robar-n-veces estado-juego 1 )
             ( robar-n-veces estado-juego 3 )
        )
   )
)

; MODIFICADO: Se le pasa la dificultad a dibujar-tablero
( define ( motor-juego ventana estado-juego dificultad )
   ( begin
      ( dibujar-tablero ventana estado-juego dificultad )
      
      ( if ( es-victoria? estado-juego )
           ( begin
               ( ( draw-solid-rectangle ventana ) ( make-posn 250 250 ) 400 100 "yellow" )
               ( ( draw-string ventana ) ( make-posn 350 300 ) "SECUENCIA DE VICTORIA" "black" )
           )
           ( turno-paso1 ventana estado-juego dificultad ( obtener-clic-zona ventana ) )
      )
   )
)

( define ( turno-paso1 ventana estado-juego dificultad zona )
   ( if ( = zona 0 )
        ( motor-juego ventana estado-juego dificultad )
        ( if ( = zona 1 )
             ( motor-juego ventana ( accion-robar estado-juego dificultad ) dificultad )
             ( turno-paso2 ventana estado-juego dificultad zona ( obtener-clic-zona ventana ) )
        )
   )
)

( define ( validar-cambio-estado ventana estado-juego nuevo-estado dificultad )
   ( if ( string=? estado-juego nuevo-estado )
        ( begin
           ( ( draw-solid-rectangle ventana ) ( make-posn 300 280 ) 300 50 "black" )
           ( ( draw-string ventana ) ( make-posn 350 310 ) "ERROR: MOVIMIENTO NO VALIDO" "red" )
           ( sleep 1 ) 
           ( motor-juego ventana estado-juego dificultad )
        )
        ( motor-juego ventana nuevo-estado dificultad )
   )
)

( define ( turno-paso2 ventana estado-juego dificultad zona-origen zona-destino )
   ( if ( = zona-destino 0 )
        ( motor-juego ventana estado-juego dificultad )
        ( validar-cambio-estado 
             ventana estado-juego 
             ( procesar-movimiento estado-juego zona-origen zona-destino ) 
             dificultad
        )
   )
)

( define ( cambiar-zona estado-juego zona-objetivo nuevo-texto )
   ( string-append
     ( if ( = zona-objetivo 1 ) nuevo-texto ( obtener-zona estado-juego 1 ) ) "-"
     ( if ( = zona-objetivo 2 ) nuevo-texto ( obtener-zona estado-juego 2 ) ) "-"
     ( if ( = zona-objetivo 3 ) nuevo-texto ( obtener-zona estado-juego 3 ) ) "-"
     ( if ( = zona-objetivo 4 ) nuevo-texto ( obtener-zona estado-juego 4 ) ) "-"
     ( if ( = zona-objetivo 5 ) nuevo-texto ( obtener-zona estado-juego 5 ) ) "-"
     ( if ( = zona-objetivo 6 ) nuevo-texto ( obtener-zona estado-juego 6 ) ) "-"
     ( if ( = zona-objetivo 7 ) nuevo-texto ( obtener-zona estado-juego 7 ) ) "-"
     ( if ( = zona-objetivo 8 ) nuevo-texto ( obtener-zona estado-juego 8 ) ) "-"
     ( if ( = zona-objetivo 9 ) nuevo-texto ( obtener-zona estado-juego 9 ) ) "-"
     ( if ( = zona-objetivo 10 ) nuevo-texto ( obtener-zona estado-juego 10 ) ) "-"
     ( if ( = zona-objetivo 11 ) nuevo-texto ( obtener-zona estado-juego 11 ) ) "-"
     ( if ( = zona-objetivo 12 ) nuevo-texto ( obtener-zona estado-juego 12 ) ) "-"
     ( if ( = zona-objetivo 13 ) nuevo-texto ( obtener-zona estado-juego 13 ) )
     )
   )

( define ( quitar-carta texto-zona )
   ( if ( or ( string=? texto-zona "Vacio" ) ( <= ( string-length texto-zona ) 2 ) )
        "Vacio"
        ( substring texto-zona 0 ( - ( string-length texto-zona ) 2 ) )
   )
)

( define ( agregar-carta texto-zona nueva-carta )
   ( if ( string=? texto-zona "Vacio" )
        nueva-carta
        ( string-append texto-zona nueva-carta )
   )
)

( define ( aplicar-movimiento estado-juego zona-origen zona-destino bloque-a-mover )
   ( if ( string=? bloque-a-mover "" ) 
        estado-juego
        ( cambiar-zona 
             ( cambiar-zona estado-juego zona-origen 
                  ( revelar-tope ( quitar-bloque ( obtener-zona estado-juego zona-origen ) bloque-a-mover ) ) 
             )
             zona-destino
             ( agregar-carta ( obtener-zona estado-juego zona-destino ) bloque-a-mover )
        )
   )
)

( define ( procesar-movimiento estado-juego zona-origen zona-destino )
   ( procesar-movimiento-validado 
        estado-juego 
        zona-origen 
        zona-destino
        ( obtener-que-mover 
             zona-origen 
             ( obtener-zona estado-juego zona-origen ) 
             zona-destino 
             ( obtener-tope ( obtener-zona estado-juego zona-destino ) )
        )
   )
)

( define ( procesar-movimiento-validado estado-juego zona-origen zona-destino bloque-a-mover )
   ( if ( movimiento-bloque-permitido? 
             zona-destino 
             ( obtener-zona estado-juego zona-destino ) 
             ( obtener-tope ( obtener-zona estado-juego zona-destino ) )
             bloque-a-mover )
        ( aplicar-movimiento estado-juego zona-origen zona-destino bloque-a-mover )
        estado-juego
   )
)

( define mazo-ordenado "AP2P3P4P5P6P7P8P9PTPJPQPKPAT2T3T4T5T6T7T8T9TTTJTQTKTAC2C3C4C5C6C7C8C9CTCJCQCKCAD2D3D4D5D6D7D8D9DTDJDQDKD" )

( define ( mezclar mazo-viejo mazo-nuevo )
   ( if ( = ( string-length mazo-viejo ) 0 )
        mazo-nuevo 
        ( mezclar-paso mazo-viejo 
                       mazo-nuevo 
                       ( * ( random ( / ( string-length mazo-viejo ) 2 ) ) 2 ) )
   )
)

( define ( mezclar-paso mazo-viejo mazo-nuevo indice )
   ( mezclar 
      ( string-append ( substring mazo-viejo 0 indice ) 
                      ( substring mazo-viejo ( + indice 2 ) ( string-length mazo-viejo ) ) )
      ( string-append mazo-nuevo 
                      ( substring mazo-viejo indice ( + indice 2 ) ) )
   )
)

( define ( crear-juego-nuevo mazo-mezclado )
   ( string-append
      ( substring mazo-mezclado 56 104 ) "-"
      "Vacio-Vacio-Vacio-Vacio-Vacio-"
      ( preparar-columna ( substring mazo-mezclado 0 2 ) ) "-" 
      ( preparar-columna ( substring mazo-mezclado 2 6 ) ) "-" 
      ( preparar-columna ( substring mazo-mezclado 6 12 ) ) "-"
      ( preparar-columna ( substring mazo-mezclado 12 20 ) ) "-"
      ( preparar-columna ( substring mazo-mezclado 20 30 ) ) "-"
      ( preparar-columna ( substring mazo-mezclado 30 42 ) ) "-"
      ( preparar-columna ( substring mazo-mezclado 42 56 ) ) 
   )
)

( define ( es-victoria? estado-juego )
   ( and ( = ( string-length ( obtener-zona estado-juego 3 ) ) 26 )
         ( = ( string-length ( obtener-zona estado-juego 4 ) ) 26 )
         ( = ( string-length ( obtener-zona estado-juego 5 ) ) 26 )
         ( = ( string-length ( obtener-zona estado-juego 6 ) ) 26 )
   )
)

( define ( iniciar-juego ventana estado-inicial )
   ( begin
      ( display "Defina parámetro de dificultad operativa:\n" ) 
      ( display "  [1] Nivel base (Extracción de una carta)\n" )
      ( display "  [2] Nivel avanzado (Extracción de 3 cartas)\n" )
      ( display "Ingrese valor numérico (1 o 2) y ejecute retorno de cartas (Enter): " )
      
      ( motor-juego ventana estado-inicial ( read ) )
   )
)

( iniciar-juego solitario ( crear-juego-nuevo ( mezclar mazo-ordenado "" ) ) )