#lang racket
( require graphics/graphics )
( open-graphics )
( define memorama ( open-viewport "memorama" 900 700 ) )
( ( draw-viewport memorama ) "darkred" )
( define ( casillas count x y )
   ( if ( <= count 16 )
        ( begin
           ( ( draw-solid-rectangle memorama ) ( make-posn x y ) 100 150 )
           ( if ( = ( remainder count 4 ) 0 )
                ( casillas ( + count 1 ) 30 ( + y 160 ) )
                ( casillas ( + count 1 ) ( + x 110 ) y )
                )
           )
        (void)
        )
   )
( casillas 1 30 10 )

( define ( letraTablero tablero posicion )
   ( substring tablero posicion ( + posicion 1 ) )
)
( define ( aparecer-imagen posicion letra  )
   ( ( draw-pixmap memorama ) ( string-append letra ".jpg" ) ( make-posn ( + ( * ( remainder posicion 4 ) 110 ) 30 )
                                                                         ( + ( * ( quotient posicion 4 ) 160 ) 10 ) ) )
)

( define radar "0000000000000000" )

( define ( changeRadar radarActual posicion nuevo-valor )
   ( string-append ( substring radarActual 0 posicion )
                   nuevo-valor
                   ( substring radarActual ( + posicion 1 ) )
   )
)


( define ( ranTable letras-restantes )
   ( if ( = ( string-length letras-restantes ) 0 )
        ""
        ( revolver-fichas letras-restantes ( random ( string-length letras-restantes ) ) )
   )
)

( define ( revolver-fichas letras-restantes posicion )
   ( string-append ( substring letras-restantes posicion ( + posicion 1 ) )
                   ( ranTable ( string-append ( substring letras-restantes 0 posicion )
                                              ( substring letras-restantes ( + posicion 1 ) )
                               ) 
                   )
   )
)
( define ( esperar-clic radar-actual tablero turno j1 j2 )
   ( procesar-coordenada ( mouse-click-posn ( get-mouse-click memorama  ) ) turno j1 j2 )
 )

( define ( procesar-coordenada posicion radar-actual tablero turno j1 j2 )
   ( if ( and ( >= ( posn-x posicion ) 30 ) ( >= ( posn-y posicion ) 10 ) ( <= ( posn-x posicion ) 470 )( <= ( posn-y posicion ) 650 )
              ( < ( remainder ( - ( posn-x posicion ) 30 ) 110 ) 100 )
              ( < ( remainder ( - ( posn-y posicion ) 10 ) 160 ) 150 )
        )
        ( revisar-jugada ( + ( * ( quotient ( - ( posn-y posicion ) 10 ) 160 ) 4 ) 
                             ( quotient ( - ( posn-x posicion ) 30 ) 110 ) ) radar-actual tablero turno j1 j2 )
        ( esperar-clic radar-actual tablero turno j1 j2 )
   )
)

( define ( revisar-jugada posicion radar-actual tablero turno j1 j2 )
   ( if ( string=? ( substring radar-actual posicion ( + posicion 1 ) ) "0" )
        ( begin
           ( changeRadar radar-actual posicion ( letraTablero tablero posicion ) )
           ( aparecer-imagen posicion ( letraTablero tablero posicion ) )
         )
        ""
    )
)

( esperar-clic radar ( ranTable "AABB" ) 1 1 1 )