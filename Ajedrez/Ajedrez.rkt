#lang racket
#|
===========================================================================
 Autor:            Ing(c) Miguel Ángel Alonso Martínez
 Lenguaje:         Racket
 Versión:          9.1
 Presentado a:     Doctor Ricardo Moreno Laverde
 Universidad:      Universidad Tecnológica de Pereira
 Programa:         Ingeniería de Sistemas y Computación
 Asignatura:       Programación I - IS105
---------------------------------------------------------------------------
 Descriptivo del programa:
 Este programa implementa un juego de ajedrez completo para dos jugadores,
 con modo gráfico e interacción mediante el mouse. El juego permite a dos
 jugadores turnarse para mover las fichas del ajedrez siguiendo las reglas
 oficiales del juego. El programa valida cada movimiento según las reglas
 de cada pieza, detecta jugadas inválidas, verifica el jaque, el jaque mate
 y la coronación de peones. El estado del tablero se representa internamente
 mediante un string de 64 caracteres donde cada carácter corresponde a una
 casilla del tablero. Las fichas negras se representan con letras mayúsculas
 (T=Torre, C=Caballo, A=Alfil, D=Dama, R=Rey, P=Peón) y las blancas con
 números (2=Torre, 3=Caballo, 4=Alfil, 5=Dama, 6=Rey, 1=Peón).
---------------------------------------------------------------------------
 Restricciones del programa:
 - Solo se utilizan strings y sus funciones de manejo
 - No se utilizan vectores, matrices ni listas
 - No se utilizan funciones que rompan la inmutabilidad (set!, string-set!)
 - La única función de impresión utilizada es printf
 - Código de autoría propia: compartir ideas, no código
===========================================================================
|#
( require graphics/graphics )
( open-graphics )
( define ajedrez ( open-viewport "Chess" 1000 600 ) )
; ajedrez: Identificador del viewport principal donde se dibuja el juego

( ( ( draw-pixmap-posn "tablero.jpg" ) ajedrez ) ( make-posn 0 0 ) ) ;Tablero del juego
( ( ( draw-pixmap-posn "title.png" ) ajedrez ) ( make-posn 600 0 ) ) ;Título "Ajedrez"
( ( ( draw-pixmap-posn "turno.png" ) ajedrez ) ( make-posn 600 142 ) ) ;Imagen de "Turno de"
( ( ( draw-pixmap-posn "ATR.png" ) ajedrez ) ( make-posn 800 479 ) ) ;Autor del juego
( ( ( draw-pixmap-posn "BT.png" ) ajedrez ) ( make-posn 600 479 ) ) ;Botón para terminar el juego

( define radar { string-append
; radar: String de 64 caracteres que representa el estado del tablero.
; Cada carácter corresponde a una casilla del tablero de izquierda a derecha
; y de arriba hacia abajo. Los espacios representan casillas vacías.
; Fichas negras: T=Torre C=Caballo A=Alfil D=Dama R=Rey P=Peón
; Fichas blancas: 2=Torre 3=Caballo 4=Alfil 5=Dama 6=Rey 1=Peón
                   "TCADRACT"
                   "PPPPPPPP"
                   "        "
                   "        "
                   "        "
                   "        "
                   "11111111"
                   "23456432"
                }
)

( define ( Organize count radar x y ) ;Función que organiza de forma recursiva las fichas en el tablero
; count: Contador que recorre las 64 posiciones del string radar
; radar: String que representa el estado actual del tablero
; x:     Coordenada horizontal en píxeles donde se dibuja la ficha actual
; y:     Coordenada vertical en píxeles donde se dibuja la ficha actual
  ( if ( < count 64 ) ; El tablero tiene 64 casillas
       ( if ( char=? ( string-ref radar count ) #\space ) ; Si es espacio, no se dibuja, solo se pasa a la siguiente posición
            ( if ( = ( remainder ( + count 1 ) 8 ) 0 ) ; Revisa si en la siguiente posición hay cambio de fila o de columna
                 ( Organize ( + count 1 ) radar 60 ( + y 60 ) ) ; Salto de fila
                 ;else
                 ( Organize ( + count 1 ) radar ( + x 60 ) y ) ; Siguiente columna
            );end if
            ;else
            ; Si hay ficha, se dibuja y se pasa a la siguiente posición
            ( begin
               ( ( ( draw-pixmap-posn ( string-append ( string ( string-ref radar count ) ) ".png" ) ) ajedrez ) ( make-posn x y ) )
               ( if ( = ( remainder ( + count 1 ) 8 ) 0 ) ; Revisa si en la siguiente posición hay cambio de fila o de columna
                    ( Organize ( + count 1 ) radar 60 ( + y 60 ) ) ; Salto de fila
                    ( Organize ( + count 1 ) radar ( + x 60 ) y ) ; Siguiente columna
               );end if
            );end begin
       );end if
       ;else
       ( void )
  );end if
);end function

( Organize 0 radar 60 60 ) ;Llamada al tablero inicial

;FUNCIONES PARA POSICIONES Y FICHAS

( define ( borrar-casilla PI ) ;Función que dibuja el cuadro del color correcto en la casilla de origen al mover una ficha, evitando que quede la imagen anterior
; PI: Posición inicial (0-63) de la ficha que se movió
   ( if ( = ( remainder ( + ( fila PI ) ( columna PI ) ) 2 ) 0 ) ; Si la suma de la fila y columna es par, significa que va un cuadro blanco
        ( ( ( draw-pixmap-posn "cuadroB.jpg" ) ajedrez ) ( make-posn ( + 60 ( * ( columna PI ) 60 ) ) ( + 60 ( * ( fila PI ) 60 ) ) ) )
        ;else
        ( ( ( draw-pixmap-posn "cuadroN.jpg" ) ajedrez ) ( make-posn ( + 60 ( * ( columna PI ) 60 ) ) ( + 60 ( * ( fila PI ) 60 ) ) ) )
   );end if
);end function

( define ( CalcPosition posn ) ;Función que convierte coordenadas en píxeles del mouse a posición en el string radar
; posn: Estructura posn con coordenadas x,y del clic del mouse en píxeles
   ( + ( * ( quotient ( - ( posn-y posn ) 60 ) 60 ) 8 )
       ( quotient ( - ( posn-x posn ) 60 ) 60 )
   )
);end function

( define ( es-blanco? ficha ) ;Función que revisa si la ficha entregada es de color blanco
; ficha: String de un carácter que representa la ficha a evaluar
  ( or ( string=? ficha "1" ) ( string=? ficha "2" ) ( string=? ficha "3" )
       ( string=? ficha "4" ) ( string=? ficha "5" ) ( string=? ficha "6" )
  )
);end function

( define ( es-negro? ficha ) ;Función que revisa si la ficha entregada es de color negro
; ficha: String de un carácter que representa la ficha a evaluar
  ( or ( string=? ficha "P" ) ( string=? ficha "T" ) ( string=? ficha "C" )
       ( string=? ficha "A" ) ( string=? ficha "D" ) ( string=? ficha "R" )
  )
);end function

( define ( mismo-equipo? f1 f2 ) ; Función que compara dos fichas y retorna #t si son del mismo equipo
; f1: String de un carácter que representa la primera ficha a comparar
; f2: String de un carácter que representa la segunda ficha a comparar
  ( if ( es-blanco? f1 ) ;Revisa si la primera es blanca, y si es así revisa si la otra también
       ( if ( es-blanco? f2 ) #t #f )
       ;else
       ( if ( es-negro? f1 ) ;Revisa si la primera es negra, y si es así revisa si la otra también
            ( if ( es-negro? f2 ) #t #f )
            ;else
            #f ) ; Retorna #f si f1 es un espacio en blanco
  );end if
);end function

( define ( sacar-ficha radar pos ) ;Función que extrae el carácter en una posición del string radar
; radar: String de 64 caracteres con el estado del tablero
; pos:   Posición (0-63) de la casilla a consultar
   ( string ( string-ref radar pos ) )
);end function

;FUNCIONES PARA OBTENER EL NÚMERO DE FILA Y DE COLUMNA

( define ( fila pos ) ;Función que calcula el número de fila (0-7) de una posición del tablero
; pos: Posición (0-63) en el string radar
   ( quotient pos 8 )
);end function

( define ( columna pos ) ;Función que calcula el número de columna (0-7) de una posición del tablero
; pos: Posición (0-63) en el string radar
   ( remainder pos 8 )
);end function

( define ( dif-abs distance1 distance2 ) ;Función que calcula la diferencia absoluta entre dos valores numéricos
; distance1: Primer valor numérico a comparar
; distance2: Segundo valor numérico a comparar
   ( abs ( - distance1 distance2 ) )
);end function

( define ( camino-libre? radar pos-actual PF paso ) ;Función recursiva que verifica si no hay fichas entre dos posiciones del tablero
; radar:      String de 64 caracteres con el estado del tablero
; pos-actual: Posición actual (0-63) que se está evaluando en el recorrido
; PF:         Posición final (0-63) o destino del movimiento
; paso:       Incremento entre casillas según la dirección del movimiento
   ( if ( = pos-actual PF ) ;Si se llega a la posición final significa que el camino está libre
        #t
        ;else
        ( if ( string=? ( sacar-ficha radar pos-actual ) " " ) ;Verifica que en el espacio evaluado esté un espacio
             ( camino-libre? radar ( + pos-actual paso ) PF paso )
             ;else
             #f
        );end if
   );end if
);end function

( define ( obtener-paso PI PF ) ;Función que determina el incremento para recorrer el camino entre dos posiciones en movimientos horizontales o verticales
; PI: Posición inicial (0-63) en el string radar
; PF: Posición final (0-63) en el string radar
   ( if ( = ( fila PI ) ( fila PF ) ) ;Si están en la misma fila pasa a mirar si continúa a la derecha o a la izquierda
        ( if ( > PI PF )
             -1
             ;else
             1
        );end if
        ( if ( = ( columna PI ) ( columna PF ) ) ;Si están en la misma columna pasa a mirar si continúa para arriba o para abajo
             ( if ( > PI PF )
                  -8
                  ;else
                  8
             );end if
             ;else
             0
        );end if
   );end if
);end function

( define ( obtener-paso-diagonal PI PF ) ;Función que determina el incremento para recorrer el camino entre dos posiciones en movimientos diagonales
; PI: Posición inicial (0-63) en el string radar
; PF: Posición final (0-63) en el string radar
   ( if ( > PI PF )
        ( if ( > ( columna PI ) ( columna PF ) )
             -9
             ;else
             -7
        );end if
        ;else
        ( if ( < ( columna PI ) ( columna PF ) )
             9
             ;else
             7
        );end if
   );end if
);end function

;FUNCIONES PARA CORONACIÓN DE PEONES

( define ( draw-rectangles x y count ) ;Función recursiva que dibuja los 4 cuadrados de elección para la coronación de peones
; x:     Coordenada horizontal en píxeles del rectángulo actual
; y:     Coordenada vertical en píxeles donde se dibujan los rectángulos
; count: Contador para saber cuántos rectángulos quedan por dibujar
   ( if ( < count 4 )
        ( begin
           ( ( draw-rectangle ajedrez ) ( make-posn x y ) 100 100 )
           ( draw-rectangles ( + x 100 ) y ( + count 1 ) )
        )
        ;else
        ( ( draw-rectangle ajedrez ) ( make-posn x y ) 100 100 )
   );end if
);end function

( define ( dibujar-fichas color ) ;Función que dibuja las fichas disponibles para elegir en la coronación de peones
; color: String "N" para fichas negras o "B" para fichas blancas
   ( ( ( draw-pixmap-posn ( string-append ( if ( string=? color "N" ) "D" "5" ) ".png" ) ) ajedrez ) ( make-posn 620 320 ) )
   ( ( ( draw-pixmap-posn ( string-append ( if ( string=? color "N" ) "T" "2" ) ".png" ) ) ajedrez ) ( make-posn 720 320 ) )
   ( ( ( draw-pixmap-posn ( string-append ( if ( string=? color "N" ) "A" "4" ) ".png" ) ) ajedrez ) ( make-posn 820 320 ) )
   ( ( ( draw-pixmap-posn ( string-append ( if ( string=? color "N" ) "C" "3" ) ".png" ) ) ajedrez ) ( make-posn 920 320 ) )
);end function

( define ( revisar-clic pos color ) ;Función recursiva que espera y valida el clic del jugador al elegir la ficha de coronación
; pos:   Estructura posn con las coordenadas x,y del clic del mouse
; color: String "N" para fichas negras o "B" para fichas blancas
   ( if ( and ( >= ( posn-y pos ) 300 ) ( <= ( posn-y pos ) 400 )
              ( >= ( posn-x pos ) 600 )
        ) ;Revisa si el clic si está dentro del rango
        ( if ( < ( posn-x pos ) 699 )
             ( if ( string=? color "N" ) "D" "5" ) ;Eligió la reina
             ;else
             ( if ( < ( posn-x pos ) 799 )
                  ( if ( string=? color "N" ) "T" "2" ) ;Eligió la torre
                  ;else
                  ( if ( < ( posn-x pos ) 899 )
                       ( if ( string=? color "N" ) "A" "4" ) ;Eligió el alfil
                       ;else
                       ( if ( <= ( posn-x pos ) 1000 )
                            ( if ( string=? color "N" ) "C" "3" ) ;Eligió el caballo
                            ( if ( string=? color "N" ) "C" "3" )
                       );end if
                  );end if
             );end if
        );end if
        ;else
        ( revisar-clic ( mouse-click-posn ( get-mouse-click ajedrez ) ) color ) ;En caso del clic no estar dentro del rango, se llama a sí misma esperando otra respuesta
   );end if
);end function

( define ( procesar-coronacion radar color PI PF turno ficha-elegida ) ;Función que procesa la coronación verificando jaque y jaque mate tras la elección de ficha
; radar:         String de 64 caracteres con el estado actual del tablero
; color:         String "N" si coronó un peón negro, "B" si coronó un peón blanco
; PI:            Posición inicial (0-63) del peón que coronó
; PF:            Posición final (0-63) donde coronó el peón
; turno:         Número entero que indica el turno actual del juego
; ficha-elegida: String con la ficha elegida por el jugador para reemplazar el peón
   ( ( draw-solid-rectangle ajedrez ) ( make-posn 600 250 ) 400 200 "white" )
   ( if ( string=? color "N" )
        ( if ( en-jaque? ( ChangePos radar PI PF ficha-elegida ) #\B ( pos-rey #\B ( ChangePos radar PI PF ficha-elegida ) 0 ) 0 )
             ( if ( jaque-mate? ( ChangePos radar PI PF ficha-elegida ) ( pos-rey #\B ( ChangePos radar PI PF ficha-elegida ) 0 ) "6" ( + turno 1 ) #\B )
                  ( finalizar-juego ( ChangePos radar PI PF ficha-elegida ) PI PF )
                  ( begin
                     ( ( ( draw-pixmap-posn "Jaque.png" ) ajedrez ) ( make-posn 600 270 ) )
                     ( ChangeFile ( ChangePos radar PI PF ficha-elegida ) turno PI PF )
                  )
             )
             ( ChangeFile ( ChangePos radar PI PF ficha-elegida ) turno PI PF )
        )
        ;else
        ( if ( en-jaque? ( ChangePos radar PI PF ficha-elegida ) #\N ( pos-rey #\N ( ChangePos radar PI PF ficha-elegida ) 0 ) 0 )
             ( if ( jaque-mate? ( ChangePos radar PI PF ficha-elegida ) ( pos-rey #\N ( ChangePos radar PI PF ficha-elegida ) 0 ) "R" ( + turno 1 ) #\N )
                  ( finalizar-juego ( ChangePos radar PI PF ficha-elegida ) PI PF )
                  ( begin
                     ( ( ( draw-pixmap-posn "Jaque.png" ) ajedrez ) ( make-posn 600 270 ) )
                     ( ChangeFile ( ChangePos radar PI PF ficha-elegida ) turno PI PF )
                  )
             )
             ( ChangeFile ( ChangePos radar PI PF ficha-elegida ) turno PI PF )
        )
   )
);end function

( define ( coronacion-peones radar color PI PF turno ) ;Función que muestra la interfaz de selección de ficha cuando un peón corona
; radar:  String de 64 caracteres con el estado actual del tablero
; color:  String "N" si coronó un peón negro, "B" si coronó un peón blanco
; PI:     Posición inicial (0-63) del peón que coronó
; PF:     Posición final (0-63) donde coronó el peón
; turno:  Número entero que indica el turno actual del juego
   ( ( draw-solid-rectangle ajedrez ) ( make-posn 600 250 ) 400 200 "white" )
   ( draw-rectangles 600 300 1 ) ;Los rectángulos de elección
   ( ( draw-string ajedrez ) ( make-posn 760 270 ) "Elija una ficha" "black" )
   ( dibujar-fichas color ) ;Las fichas de elección
   ( procesar-coronacion radar color PI PF turno
        ( revisar-clic ( mouse-click-posn ( get-mouse-click ajedrez ) ) color )
   )
);end function

;FUNCIÓN QUE IMPRIME JUGADA INVÁLIDA
( define ( print-JI ) ;Función que muestra la imagen de jugada inválida en el panel derecho
   ( ( ( draw-pixmap-posn "JI.png" ) ajedrez ) ( make-posn 600 270 ) )
);end function

;FUNCIÓN QUE IMPRIME JUGADA INVÁLIDA REY EN JAQUE
( define ( print-JI-RJ ) ;Función que muestra la imagen de jugada inválida por rey en jaque en el panel derecho
   ( ( ( draw-pixmap-posn "JI-RJ.png" ) ajedrez ) ( make-posn 600 270 ) )
);end function

;FUNCIÓN QUE IMPRIME EL JAQUE-MATE Y TERMINA EL JUEGO
( define ( finalizar-juego radar PI PF ) ;Función que muestra el tablero final y el mensaje de jaque mate terminando el juego
; radar: String de 64 caracteres con el estado final del tablero
; PI:    Posición inicial (0-63) del último movimiento realizado
; PF:    Posición final (0-63) del último movimiento realizado
   ( borrar-casilla PI )
   ( borrar-casilla PF )
   ( Organize 0 radar 60 60 )
   ( ( draw-solid-rectangle ajedrez ) ( make-posn 600 250 ) 400 200 "white" )
   ( print-JM )
);end function

( define ( print-JM ) ;Función que muestra la imagen de jaque mate en el panel derecho
   ( ( ( draw-pixmap-posn "JM.png" ) ajedrez ) ( make-posn 600 270 ) )
);end function

;FUNCIONES PARA EL JAQUE

( define ( pos-rey color radar pos ) ;Función recursiva que busca y retorna la posición del rey en el string radar
; color: Carácter #\B para rey blanco o #\N para rey negro
; radar: String de 64 caracteres con el estado actual del tablero
; pos:   Posición actual (0-63) que se está evaluando en la búsqueda
   ( if ( char=? color #\B ) ;Verifica qué ficha debe encontrar
        ( if ( string=? ( sacar-ficha radar pos ) "6" )
             pos
             ;else
             ( pos-rey color radar ( + pos 1 ) )
        );end if
        ;else
        ( if ( string=? ( sacar-ficha radar pos ) "R" )
             pos
             ;else
             ( pos-rey color radar ( + pos 1 ) )
        );end if
   );end if
);end function

( define ( en-jaque? radar color pos-rey pos ) ;Función recursiva que verifica si el rey de un bando está amenazado por alguna ficha enemiga
; radar:   String de 64 caracteres con el estado actual del tablero
; color:   Carácter #\B o #\N indicando el bando del rey que se evalúa
; pos-rey: Posición (0-63) del rey que se está evaluando
; pos:     Posición actual (0-63) que se está revisando en el recorrido
   ( if ( < pos 64 )
        ( if ( char=? color #\N ) ;Si está mirando el rey negro, debe mirar que fichas de su oponente lo puede tener en jaque
             ( if ( es-blanco? ( sacar-ficha radar pos ) )
                  ( if ( jugada-valida? radar pos pos-rey ( sacar-ficha radar pos ) 1 )
                       #t
                       ;else
                       ( en-jaque? radar color pos-rey ( + pos 1 ) )
                  );end if
                  ( en-jaque? radar color pos-rey ( + pos 1 ) )
             );end if
             ( if ( es-negro? ( sacar-ficha radar pos ) ) ; Si se revisa el jaque para el rey blanco, se revisa si sus oponentes lo puede tener en jaque
                  ( if ( jugada-valida? radar pos pos-rey ( sacar-ficha radar pos ) 2 )
                       #t
                       ;else
                       ( en-jaque? radar color pos-rey ( + pos 1 ) )
                  );end if
                  ( en-jaque? radar color pos-rey ( + pos 1 ) )
             );end if
        );end if
        #f
   );end if
);end function

;FUNCIÓN QUE VERIFICA QUE EL CLIC ESTÉ DENTRO DEL TABLERO, Y SI EL USUARIO DESEA ACABAR CON EL JUEGO

( define ( dentro-limites? coordinates ) ;Función que verifica si las coordenadas de un clic están dentro del tablero
; coordinates: Estructura posn con las coordenadas x,y del clic del mouse
   ( if ( and ( >= ( posn-y coordinates ) 60 ) ( < ( posn-y coordinates ) 540 )
              ( >= ( posn-x coordinates ) 60 ) ( < ( posn-x coordinates ) 540 )
        ) #t #f
   );end if
);end function

( define ( end? coordinates ) ;Función que verifica si el jugador hizo clic en el botón de terminar
; coordinates: Estructura posn con las coordenadas x,y del clic del mouse
   ( if ( and ( >= ( posn-x coordinates ) 600 ) ( < ( posn-x coordinates ) 800 )
              ( <= ( posn-y coordinates ) 600 ) ( >= ( posn-y coordinates ) 479 )
        ) #t #f
   );end if
);end function

( define ( EndGame ) ;Función que limpia el panel derecho cuando el jugador decide terminar el juego
   ( ( draw-solid-rectangle ajedrez ) ( make-posn 600 120 ) 400 300 "white" )
);end function

; FUNCIÓN QUE VERIFICA QUE EL TURNO ESTÉ CORRECTO

( define ( turno-correcto? turno ficha ) ;Función que verifica si la ficha seleccionada corresponde al turno actual
; turno: Número entero del turno actual (par=negras, impar=blancas)
; ficha: String de un carácter que representa la ficha seleccionada
   ( if ( = ( remainder turno 2 ) 0 ) ;Si el turno es par, debe de ser una ficha negra
        ( es-negro? ficha )
        ;else
        ( es-blanco? ficha )
   );end if
);end function

;FUNCIONES DEL JUEGO

( define ( esperar-clic radar turno PI PF ficha count coordinates ) ;Función recursiva principal que espera y gestiona los clics del jugador en el tablero
; radar:       String de 64 caracteres con el estado actual del tablero
; turno:       Número entero del turno actual del juego
; PI:          Posición inicial (0-63) de la ficha seleccionada
; PF:          Posición final (0-63) a donde se quiere mover la ficha
; ficha:       String con la ficha que está siendo movida
; count:       Contador que indica si se espera el primer (0) o segundo clic (2)
; coordinates: Estructura posn con las coordenadas del último clic registrado
   ( if ( = count 0 )
        ( begin
           ( if ( = ( remainder turno 2 ) 0 ) ;Se encarga de decidir cuál imagen imprimir para indicar de quién es el turno
                ( ( ( draw-pixmap-posn "TN.png" ) ajedrez ) ( make-posn 800 142 ) )
                ;else: Turno de las blancas
                ( ( ( draw-pixmap-posn "TB.png" ) ajedrez ) ( make-posn 800 142 ) )
           );end if
           ( esperar-clic radar turno PI PF ficha ( + count 1 ) ( mouse-click-posn ( get-mouse-click ajedrez ) ) )
        );end begin
        ;else
        ( if ( = count 1 )
             ( if ( dentro-limites? coordinates ) ;Verifica si la coordenada del clic del usuario está dentro del tablero
                  ( if ( string=? ( sacar-ficha radar ( CalcPosition coordinates ) ) " " ) ;Si el primer clic es en un espacio, no se guarda el clic
                       ( esperar-clic radar turno PI PF ficha count ( mouse-click-posn ( get-mouse-click ajedrez ) ) )
                       ;else
                       ( if ( turno-correcto? turno ( sacar-ficha radar ( CalcPosition coordinates ) ) ) ;Si se selecciona una ficha correcta, se espera para el segundo clic
                            ;Ya con la ficha inicial lista, se puede seguir con la posición final
                            ( esperar-clic radar turno ( CalcPosition coordinates ) PF ( sacar-ficha radar ( CalcPosition coordinates ) ) ( + count 1 ) ( mouse-click-posn ( get-mouse-click ajedrez ) ) )
                            ;else: si se elige la ficha que no corresponde al turno
                            ( begin
                               ( print-JI ) ;Se imprime jugada inválida
                               ( esperar-clic radar turno PI PF ficha count ( mouse-click-posn ( get-mouse-click ajedrez ) ) ) ;Vuelve a esperar el primer clic
                            );end begin
                       );end if
                  );end if
                  ;else: no se hizo el clic dentro del tablero, pero pudo hacer clic en terminar
                  ( if ( end? coordinates )
                       ( EndGame )
                       ;else
                       ( esperar-clic radar turno PI PF ficha count ( mouse-click-posn ( get-mouse-click ajedrez ) ) )
                  );end if
             );end if
             ;else: ya se tiene el primer clic
             ( if ( and ( dentro-limites? coordinates ) ( not ( = PI ( CalcPosition coordinates ) ) ) ) ; Se verifica si el segundo clic está dentro de los límites, y que no sea la misma ficha
                  ( procesar-jugada radar turno PI ( CalcPosition coordinates ) ficha ) ; Se envía a procesar jugada, a verificar si es válida la jugada deseada por el usuario
                  ;else: no se hizo el clic dentro del tablero, pero pudo hacer clic en terminar
                  ( if ( end? coordinates )
                       ( EndGame )
                       ;else
                       ( esperar-clic radar turno PI PF ficha count ( mouse-click-posn ( get-mouse-click ajedrez ) ) )
                  );end if
             );end if
        );end if
   );end if
);end function

( define ( procesar-jugada radar turno PI PF ficha ) ;Función que valida y procesa la jugada deseada por el usuario
; radar: String de 64 caracteres con el estado actual del tablero
; turno: Número entero del turno actual del juego
; PI:    Posición inicial (0-63) de la ficha a mover
; PF:    Posición final (0-63) a donde se quiere mover la ficha
; ficha: String de un carácter con la ficha que se está moviendo
   ( if ( = ( remainder turno 2 ) 0 )
        ; Si el residuo es 0 quiere decir que es el turno de las negras
        ( if ( jugada-valida? radar PI PF ficha turno ) ;Verifica que la jugada sea válida
             ; Se verifica si la jugada del mismo, deja al propio rey negro en jaque, se devuelve como jugada inválida
             ( if ( en-jaque? ( ChangePos radar PI PF ficha ) #\N ( pos-rey #\N ( ChangePos radar PI PF ficha ) 0 ) 0 )
                  ( begin
                     ; Si en la jugada pasada, lo dejaron en jaque, y volvió a quedar se pone Jugada Inválida Rey en Jaque
                     ( if ( en-jaque? radar #\N ( pos-rey #\N radar 0 ) 0 )
                          ( print-JI-RJ )
                          ( print-JI )
                     );end if
                     ( esperar-clic radar turno 0 0 0 0 0 )
                  );end begin
                  ;else
                  ; Si todo es legal y el rey está a salvo, se verifica si la ficha es un peón coronando
                  ( if ( and ( string=? ficha "P" ) ( = ( fila PF ) 7 ) )
                       ( coronacion-peones radar "N" PI PF turno )
                       ;else
                       ( begin
                          ; Se verifica que con la jugada de las negras, haya quedado el rey blanco en jaque
                          ( ( draw-solid-rectangle ajedrez ) ( make-posn 600 250 ) 400 200 "white" ) ; se limpia el espacio de anuncios
                          ( if ( en-jaque? ( ChangePos radar PI PF ficha ) #\B ( pos-rey #\B ( ChangePos radar PI PF ficha ) 0 ) 0 ) ; Se revisa si el rey blanco quedó en jaque
                               ( if ( jaque-mate? ( ChangePos radar PI PF ficha ) ( pos-rey #\B ( ChangePos radar PI PF ficha ) 0 ) "6" ( + turno 1 ) #\B ) ;Si es jaque-mate, finalizar el juego
                                    ( finalizar-juego ( ChangePos radar PI PF ficha ) PI PF )
                                    ( begin
                                       ( ( ( draw-pixmap-posn "Jaque.png" ) ajedrez ) ( make-posn 600 270 ) )
                                       ( ChangeFile ( ChangePos radar PI PF ficha ) turno PI PF )
                                    );end begin
                               );end if
                               ;else
                               ( begin
                                  ( ( draw-solid-rectangle ajedrez ) ( make-posn 600 250 ) 400 200 "white" )
                                  ( ChangeFile ( ChangePos radar PI PF ficha ) turno PI PF )
                               );end begin
                          );end if
                       );end begin
                  );end if
             );end if
             ;else
             ( begin
                ; Si en la jugada pasada, lo dejaron en jaque, y volvió a quedar se pone Jugada Inválida Rey en Jaque
                ( if ( en-jaque? radar #\N ( pos-rey #\N radar 0 ) 0 )
                     ( print-JI-RJ )
                     ( print-JI )
                );end if
                ( esperar-clic radar turno 0 0 0 0 0 )
             );end begin
        );end if
        ;else: Turno de las blancas
        ( if ( jugada-valida? radar PI PF ficha turno )
             ; Se verifica si la jugada del mismo, deja al propio rey blanco en jaque
             ( if ( en-jaque? ( ChangePos radar PI PF ficha ) #\B ( pos-rey #\B ( ChangePos radar PI PF ficha ) 0 ) 0 )
                  ; Si es jaque a si mismo, se marca Jugada Inválida
                  ( begin
                     ; Si en la jugada pasada, lo dejaron en jaque, y volvió a quedar en jaque se pone Jugada Inválida Rey en Jaque
                     ( if ( en-jaque? radar #\B ( pos-rey #\B radar 0 ) 0 )
                          ( print-JI-RJ )
                          ( print-JI )
                     );end if
                     ( esperar-clic radar turno 0 0 0 0 0 )
                  );end begin
                  ;else: Si todo es legal y el rey está a salvo, se mira si es un peón coronando
                  ( if ( and ( string=? ficha "1" ) ( = ( fila PF ) 0 ) )
                       ( coronacion-peones radar "B" PI PF turno )
                       ;else
                       ( begin
                          ( ( draw-solid-rectangle ajedrez ) ( make-posn 600 250 ) 400 200 "white" )
                          ; Se verifica, si con ese movimiento, se dejó al rey negro en jaque
                          ( if ( en-jaque? ( ChangePos radar PI PF ficha ) #\N ( pos-rey #\N ( ChangePos radar PI PF ficha ) 0 ) 0 )
                               ( if ( jaque-mate? ( ChangePos radar PI PF ficha ) ( pos-rey #\N ( ChangePos radar PI PF ficha ) 0 ) "R" ( + turno 1 ) #\N )
                                    ( finalizar-juego ( ChangePos radar PI PF ficha ) PI PF )
                                    ( begin
                                       ( ( ( draw-pixmap-posn "Jaque.png" ) ajedrez ) ( make-posn 600 270 ) )
                                       ( ChangeFile ( ChangePos radar PI PF ficha ) turno PI PF )
                                    );end begin
                               );end if
                               ;else
                               ( begin
                                  ( ( draw-solid-rectangle ajedrez ) ( make-posn 600 250 ) 400 200 "white" )
                                  ( ChangeFile ( ChangePos radar PI PF ficha ) turno PI PF )
                               );end begin
                          );end if
                       );end begin
                  );end if
             );end if
             ;else
             ( begin
                ; Si en la jugada pasada, lo dejaron en jaque, y volvió a quedar se pone Jugada Inválida Rey en Jaque
                ( if ( en-jaque? radar #\B ( pos-rey #\B radar 0 ) 0 )
                     ( print-JI-RJ )
                     ( print-JI )
                );end if
                ( esperar-clic radar turno 0 0 0 0 0 )
             );end begin
        );end if
   );end if
);end function

( define ( movimiento-legal? radar PI PF ficha turno ) ;Función que verifica que el movimiento que el usuario quiere hacer sea legal según las reglas del ajedrez
; radar: String de 64 caracteres con el estado actual del tablero
; PI:    Posición inicial (0-63) de la ficha a mover
; PF:    Posición final (0-63) a donde se quiere mover la ficha
; ficha: String de un carácter con la ficha que se está moviendo
; turno: Número entero del turno actual del juego
   ( if ( string=? ficha "1" ) ;Movimientos para el peón blanco
        ( if ( = PF ( - PI 8 ) )
             ( if ( string=? ( sacar-ficha radar PF ) " " ) #t #f ) ; Puede moverse para adelante, si está la casilla vacía, no puede comer en vertical
             ;else
             ( if ( = PF ( - PI 16 ) ) ; Puede moverse 2 filas si está en la posición inicial
                  ( if ( and ( = ( fila PI ) 6 ) ( string=? ( sacar-ficha radar PF ) " " ) )
                       ( camino-libre? radar ( - PI 8 ) PF -8 ) ; Se verifica si está libre el camino para el peón moverse 2 posiciones
                       #f
                  );end if
                  ;else
                  ( if ( = PF ( - PI 7 ) ) ; Revisa si el peón quiere comer en diagonal
                       ( if ( = ( columna PI ) 7 ) ; No puede comer en esta dirección al estar en el borde derecho
                            #f
                            ( if ( string=? ( sacar-ficha radar PF ) " " ) #f #t ) ; Se revisa que el movimiento es para comer una ficha, en caso contrario, el movimiento no es legal
                       );end if
                       ;else
                       ( if ( = PF ( - PI 9 ) ) ; Revisa si el peón quiere comer en diagonal
                            ( if ( = ( columna PI ) 0 ) ; No puede comer en esta dirección al estar en el borde izquierdo
                                 #f
                                 ;else
                                 ( if ( string=? ( sacar-ficha radar PF ) " " ) #f #t ) ; Se revisa que el movimiento es para comer una ficha, en caso contrario, el movimiento no es legal
                            );end if
                            #f
                       );end if
                  );end if
             );end if
        );end if
        ( if ( string=? ficha "P" ) ;Movimientos para el peón negro
             ( if ( = PF ( + PI 8 ) )
                  ( if ( string=? ( sacar-ficha radar PF ) " " ) #t #f ) ; Para que sea válido en este caso el movimiento del peón, no debe haber ninguna ficha en este espacio
                  ;else
                  ( if ( = PF ( + PI 16 ) )
                       ( if ( and ( = ( fila PI ) 1 ) ( string=? ( sacar-ficha radar PF ) " " ) ) ;Si está en fila 1, tiene la capacidad de moverse 2 posiciones
                            ( camino-libre? radar ( + PI 8 ) PF 8 ) ; Se verifica si está libre el camino para el peón moverse 2 posiciones
                            #f
                       );end if
                       ;else
                       ( if ( = PF ( + PI 7 ) ) ;Si se movió 7 posiciones, debe ser para comer una ficha, de lo contrario no sería válido
                            ( if ( = ( columna PI ) 0 )
                                 #f
                                 ( if ( string=? ( sacar-ficha radar PF ) " " ) #f #t ) ;Si es una casilla vacía, no es una jugada válida
                            );end if
                            ;else
                            ( if ( = PF ( + PI 9 ) ) ;Si se movió 9 posiciones, debe ser para comer una ficha, de lo contrario no sería válido
                                 ( if ( = ( columna PI ) 7 )
                                      #f
                                      ( if ( string=? ( sacar-ficha radar PF ) " " ) #f #t ) ;Si es una casilla vacía, no es una jugada válida
                                 );end if
                                 #f
                            );end if
                       );end if
                  );end if
             );end if
             ( if ( or ( string=? ficha "3" ) ( string=? ficha "C" ) ) ;Movimientos para el caballo ( como máximo se debe mover 2 o en filas o en columnas, y en la otra solo 1 )
                  ( if ( = ( dif-abs ( fila PI ) ( fila PF ) ) 2 ) ; En caso de moverse 2 filas
                       ( if ( = ( dif-abs ( columna PI ) ( columna PF ) ) 1 ) #t #f )
                       ;else
                       ( if ( = ( dif-abs ( fila PI ) ( fila PF ) ) 1 ) ;Si no se movió mínimo una fila, no es válido
                            ( if ( = ( dif-abs ( columna PI ) ( columna PF ) ) 2 ) #t #f )
                            ;else
                            #f
                       );end if
                  );end if
                  ( if ( or ( string=? ficha "T" ) ( string=? ficha "2" ) ) ;Movimientos para la torre
                       ( if ( or ( = ( columna PI ) ( columna PF ) ) ( = ( fila PI ) ( fila PF ) ) ) ; El movimiento debe ser en la misma columna o en la misma fila
                            ( camino-libre? radar ( + PI ( obtener-paso PI PF ) ) PF ( obtener-paso PI PF ) )
                            #f
                       );end if
                       ;else
                       ( if ( or ( string=? ficha "A" ) ( string=? ficha "4" ) ) ;Movimientos para el alfil
                            ( if ( = ( dif-abs ( fila PI ) ( fila PF ) ) ( dif-abs ( columna PI ) ( columna PF ) ) ) ; Verificación diagonal, debe moverse la misma cantidad de columnas, como de filas
                                 ( camino-libre? radar ( + PI ( obtener-paso-diagonal PI PF ) ) PF ( obtener-paso-diagonal PI PF ) )
                                 #f
                            );end if
                            ( if ( or ( string=? ficha "D" ) ( string=? ficha "5" ) ) ;Movimientos para la reina
                                 ( if ( or ( = ( columna PI ) ( columna PF ) ) ( = ( fila PI ) ( fila PF ) ) )
                                      ( camino-libre? radar ( + PI ( obtener-paso PI PF ) ) PF ( obtener-paso PI PF ) )
                                      ;else (Movimientos en diagonal para la reina)
                                      ( if ( = ( dif-abs ( fila PI ) ( fila PF ) ) ( dif-abs ( columna PI ) ( columna PF ) ) )
                                           ( camino-libre? radar ( + PI ( obtener-paso-diagonal PI PF ) ) PF ( obtener-paso-diagonal PI PF ) )
                                           #f
                                      );end if
                                 );end if
                                 ( if ( or ( string=? ficha "R" ) ( string=? ficha "6" ) ) ;Movimientos para el rey, máximo se puede mover 1 posición en filas y columnas
                                      ( if ( and ( <= ( dif-abs ( fila PI ) ( fila PF ) ) 1 )
                                                 ( <= ( dif-abs ( columna PI ) ( columna PF ) ) 1 )
                                           )
                                           #t
                                           #f
                                      );end if
                                      #f
                                 );end if
                            );end if
                       );end if
                  );end if
             );end if
        );end if
   );end if
);end function

( define ( jugada-valida? radar PI PF ficha turno ) ;Función que valida completamente si una jugada es permitida verificando turno, equipo y movimiento
; radar: String de 64 caracteres con el estado actual del tablero
; PI:    Posición inicial (0-63) de la ficha a mover
; PF:    Posición final (0-63) a donde se quiere mover la ficha
; ficha: String de un carácter con la ficha que se está moviendo
; turno: Número entero del turno actual del juego
   ( if ( turno-correcto? turno ficha )
        ( if ( mismo-equipo? ficha ( sacar-ficha radar PF ) )
             #f
             ( movimiento-legal? radar PI PF ficha turno )
        );end if
        #f
   );end if
);end function

;FUNCIONES PARA EL JAQUE-MATE

( define ( dentro-tablero? pos ) ;Función que verifica si una posición numérica está dentro de los límites del tablero
; pos: Posición numérica a verificar
   ( and ( < pos 64 ) ( >= pos 0 ) )
);end function

( define ( fichas-amenaza radar ficha pos-rey radarAmenaza count turno ) ;Función recursiva que construye un string marcando con asterisco las fichas que amenazan al rey
; radar:        String de 64 caracteres con el estado actual del tablero
; ficha:        String con la ficha del rey que se está protegiendo
; pos-rey:      Posición (0-63) del rey en el tablero
; radarAmenaza: String acumulador donde se marca con asterisco cada ficha amenazante
; count:        Contador de posición actual en el recorrido (0-63)
; turno:        Número entero del turno actual del juego
   ( if ( < count 64 )
        ( if ( and ( not ( mismo-equipo? ficha ( sacar-ficha radar count ) ) )
                   ( not ( string=? ( sacar-ficha radar count ) " " ) )
                   ( jugada-valida? radar count pos-rey ( sacar-ficha radar count ) turno )
             )
             ( fichas-amenaza radar ficha pos-rey ( string-append radarAmenaza "*" ) ( + count 1 ) turno )
             ( fichas-amenaza radar ficha pos-rey ( string-append radarAmenaza " " ) ( + count 1 ) turno )
        );end if
        radarAmenaza
   );end if
);end function

( define ( puede-llegar? radar PS turno pos color ) ;Función recursiva que verifica si alguna ficha aliada puede alcanzar una posición específica sin dejar al rey en jaque
; radar: String de 64 caracteres con el estado actual del tablero
; PS:    Posición destino (0-63) que se quiere alcanzar
; turno: Número entero del turno actual del juego
; pos:   Posición actual (0-63) que se está evaluando
; color: Carácter #\B o #\N indicando el bando que intenta llegar
   ( if ( < pos 64 )
        ( if ( and ( jugada-valida? radar pos PS ( sacar-ficha radar pos ) turno )
                   ( not ( en-jaque? ( ChangePos radar pos PS ( sacar-ficha radar pos ) ) color ( pos-rey color ( ChangePos radar pos PS ( sacar-ficha radar pos ) ) 0 ) 0 ) )
             )
             #t
             ( puede-llegar? radar PS turno ( + pos 1 ) color )
        );end if
        #f
   );end if
);end function

( define ( puede-comer-amenaza? radar radarAmenaza turno pos color ) ;Función recursiva que verifica si alguna ficha aliada puede capturar a alguna de las fichas amenazantes
; radar:        String de 64 caracteres con el estado actual del tablero
; radarAmenaza: String de 64 caracteres con asteriscos en posiciones de fichas amenazantes
; turno:        Número entero del turno actual del juego
; pos:          Posición actual (0-63) que se está evaluando
; color:        Carácter #\B o #\N indicando el bando del rey amenazado
   ( if ( < pos 64 )
        ( if ( string=? ( string ( string-ref radarAmenaza pos ) ) "*" )
             ( if ( puede-llegar? radar pos turno 0 color )
                  #t
                  ( puede-comer-amenaza? radar radarAmenaza turno ( + pos 1 ) color )
             );end if
             ;else
             ( puede-comer-amenaza? radar radarAmenaza turno ( + pos 1 ) color )
        );end if
        #f
   );end if
);end function

( define ( interponer-en-camino? radar pos-amenaza pos-rey turno color paso ) ;Función recursiva que verifica si alguna ficha aliada puede interponerse entre la amenaza y el rey
; radar:       String de 64 caracteres con el estado actual del tablero
; pos-amenaza: Posición (0-63) de la ficha que amenaza al rey
; pos-rey:     Posición (0-63) del rey amenazado
; turno:       Número entero del turno actual del juego
; color:       Carácter #\B o #\N indicando el bando del rey amenazado
; paso:        Incremento entre casillas según la dirección del ataque
   ( if ( = ( + pos-amenaza paso ) pos-rey ) ; Si llegamos al rey, no hay casilla para interponerse
        #f
        ;else
        ( if ( puede-llegar? radar ( + pos-amenaza paso ) turno 0 color ) ; ¿Alguna ficha aliada puede ir a esta casilla?
             #t
             ;else
             ( interponer-en-camino? radar ( + pos-amenaza paso ) pos-rey turno color paso )
        );end if
   );end if
);end function

( define ( puede-atravesarse? radar radarAmenaza turno color count pos-rey ) ;Función recursiva que verifica si alguna ficha aliada puede bloquear el ataque al rey interponiéndose
; radar:        String de 64 caracteres con el estado actual del tablero
; radarAmenaza: String de 64 caracteres con asteriscos en posiciones de fichas amenazantes
; turno:        Número entero del turno actual del juego
; color:        Carácter #\B o #\N indicando el bando del rey amenazado
; count:        Posición actual (0-63) que se está evaluando
; pos-rey:      Posición (0-63) del rey amenazado
   ( if ( < count 64 )
        ( if ( string=? ( string ( string-ref radarAmenaza count ) ) "*" )
             ( if ( or ( string=? ( sacar-ficha radar count ) "C" ) ; El caballo no puede ser bloqueado
                       ( string=? ( sacar-ficha radar count ) "3" ) )
                  ( puede-atravesarse? radar radarAmenaza turno color ( + count 1 ) pos-rey )
                  ;else: Para torre, alfil y reina, recorre las casillas intermedias
                  ( if ( interponer-en-camino? radar count pos-rey turno color
                             ( if ( or ( = ( fila count ) ( fila pos-rey ) ) ; Se calcula el paso según la dirección de ataque
                                       ( = ( columna count ) ( columna pos-rey ) ) )
                                  ( obtener-paso count pos-rey ) ; Movimiento recto
                                  ;else
                                  ( obtener-paso-diagonal count pos-rey ) ; Movimiento diagonal
                             );end if
                        )
                       #t
                       ;else
                       ( puede-atravesarse? radar radarAmenaza turno color ( + count 1 ) pos-rey )
                  );end if
             );end if
             ;else
             ( puede-atravesarse? radar radarAmenaza turno color ( + count 1 ) pos-rey )
        );end if
        #f
   );end if
);end function

( define ( jaque-mate? radar pos-rey ficha turno color ) ;Función que determina si el rey se encuentra en jaque mate verificando escapadas, capturas e interposiciones
; radar:   String de 64 caracteres con el estado actual del tablero
; pos-rey: Posición (0-63) del rey en jaque
; ficha:   String con la ficha del rey ("6" blanco, "R" negro)
; turno:   Número entero del turno actual del juego
; color:   Carácter #\B o #\N indicando el bando del rey en jaque
     ; Verifica si el rey puede escapar a alguna de las 8 posiciones, y que esas posiciones estén dentro del tablero
     ( if ( and ( dentro-tablero? ( + pos-rey 8 ) ) ( jugada-valida? radar pos-rey ( + pos-rey 8 ) ficha turno )
                ( not ( en-jaque? ( ChangePos radar pos-rey ( + pos-rey 8 ) ficha ) color ( + pos-rey 8 ) 0 ) )
          )
          #f
          ( if ( and ( dentro-tablero? ( + pos-rey 9 ) ) ( jugada-valida? radar pos-rey ( + pos-rey 9 ) ficha turno )
                     ( not ( en-jaque? ( ChangePos radar pos-rey ( + pos-rey 9 ) ficha ) color ( + pos-rey 9 ) 0 ) )
               )
               #f
               ( if ( and ( dentro-tablero? ( + pos-rey 7 ) ) ( jugada-valida? radar pos-rey ( + pos-rey 7 ) ficha turno )
                          ( not ( en-jaque? ( ChangePos radar pos-rey ( + pos-rey 7 ) ficha ) color ( + pos-rey 7 ) 0 ) )
                    )
                    #f
                    ( if ( and ( dentro-tablero? ( + pos-rey 1 ) ) ( jugada-valida? radar pos-rey ( + pos-rey 1 ) ficha turno )
                               ( not ( en-jaque? ( ChangePos radar pos-rey ( + pos-rey 1 ) ficha ) color ( + pos-rey 1 ) 0 ) )
                         )
                         #f
                         ( if ( and ( dentro-tablero? ( - pos-rey 1 ) ) ( jugada-valida? radar pos-rey ( - pos-rey 1 ) ficha turno )
                                    ( not ( en-jaque? ( ChangePos radar pos-rey ( - pos-rey 1 ) ficha ) color ( - pos-rey 1 ) 0 ) )
                               )
                              #f
                              ( if ( and ( dentro-tablero? ( - pos-rey 9 ) ) ( jugada-valida? radar pos-rey ( - pos-rey 9 ) ficha turno )
                                         ( not ( en-jaque? ( ChangePos radar pos-rey ( - pos-rey 9 ) ficha ) color ( - pos-rey 9 ) 0 ) )
                                   )
                                   #f
                                   ( if ( and ( dentro-tablero? ( - pos-rey 8 ) ) ( jugada-valida? radar pos-rey ( - pos-rey 8 ) ficha turno )
                                              ( not ( en-jaque? ( ChangePos radar pos-rey ( - pos-rey 8 ) ficha ) color ( - pos-rey 8 ) 0 ) )
                                        )
                                        #f
                                        ( if ( and ( dentro-tablero? ( - pos-rey 7 ) ) ( jugada-valida? radar pos-rey ( - pos-rey 7 ) ficha turno )
                                                   ( not ( en-jaque? ( ChangePos radar pos-rey ( - pos-rey 7 ) ficha ) color ( - pos-rey 7 ) 0 ) ) )
                                             #f
                                             ; No puede escapar, verificar si puede comer o interponer
                                             ( if ( puede-comer-amenaza? radar ( fichas-amenaza radar ficha pos-rey "" 0 ( + turno 1 ) ) turno 0 color )
                                                  #f
                                                  ( if ( puede-atravesarse? radar ( fichas-amenaza radar ficha pos-rey "" 0 ( + turno 1 ) ) turno color 0 pos-rey )
                                                       #f
                                                       #t ; Jaque mate
                                                  );end if
                                             );end if
                                        );end if
                                   );end if
                              );end if
                         );end if
                    );end if
               );end if
          );end if
     );end if
);end function

;FUNCIONES PARA CAMBIAR LA POSICIÓN DE LAS FICHAS GRÁFICAMENTE Y EN EL STRING

( define ( ChangePos radar PI PF ficha ) ;Función que actualiza el string radar con el nuevo estado tras un movimiento
; radar: String de 64 caracteres con el estado actual del tablero
; PI:    Posición inicial (0-63) de la ficha que se mueve
; PF:    Posición final (0-63) a donde se mueve la ficha
; ficha: String de un carácter con la ficha que se está moviendo
   ( if ( < PI PF )
        ( string-append
          ( substring radar 0 PI ) " "
          ( substring radar ( + PI 1 ) PF ) ficha
          ( substring radar ( + PF 1 ) )
        )
        ( string-append
          ( substring radar 0 PF ) ficha
          ( substring radar ( + PF 1 ) PI ) " "
          ( substring radar ( + PI 1 ) )
        )
   );end if
);end function

( define ( ChangeFile radar turno PI PF ) ;Función que actualiza la representación gráfica del tablero tras un movimiento y prepara el juego para el siguiente turno
; radar: String de 64 caracteres con el nuevo estado del tablero
; turno: Número entero del turno actual del juego
; PI:    Posición inicial (0-63) del movimiento realizado
; PF:    Posición final (0-63) del movimiento realizado
   ( borrar-casilla PI )
   ( borrar-casilla PF )
   ( Organize 0 radar 60 60 )
   ( esperar-clic radar ( + turno 1 ) 0 0 0 0 0 )
);end function

( esperar-clic radar 1 0 0 0 0 0 )