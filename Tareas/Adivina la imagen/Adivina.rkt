#lang racket
(require 2htdp/image)
(require 2htdp/universe)

( define numero-azar ( random 1 19 ) )
( define nombre-archivo ( string-append ( number->string numero-azar ) ".jpg" ) )
( define foto ( bitmap/file nombre-archivo ) )
( define imagen-boton ( bitmap "boton.png" ) )


( define ( apilar-cuadros radar pos fondo );Ubica los 100 cuadros y la imagen por debajo como fonfo
   ( if ( < pos 100 )
        ( if ( char=? ( string-ref radar pos ) #\1 )
             ( place-image ( overlay ( rectangle 60 60 "outline" "black" )
                                     ( rectangle 60 60 "solid" "gray" ) 
                           )
                           ( + ( * ( remainder pos 10 ) 60 ) 30 )
                           ( + ( * ( quotient pos 10 ) 60 ) 30 )
                           ( apilar-cuadros radar ( + pos 1 ) fondo ) 
             )
             ;else
             ( place-image ( rectangle 60 60 "outline" "black" )
                           ( + ( * ( remainder pos 10 ) 60 ) 30 )
                           ( + ( * ( quotient pos 10 ) 60 ) 30 ) 
                           ( apilar-cuadros radar ( + pos 1 ) fondo )
             )
        );end if
        ;else
        fondo
   );end if
);end function

( define ( dibujar-opciones );Dibuja las opciones
   ( above ( overlay ( text "1. Torre Eiffel" 16 "black" )              ( rectangle 250 30 "outline" "black" ) )
           ( overlay ( text "2. Estatua de la Libertad " 16 "black" )   ( rectangle 250 30 "outline" "black" ) )
           ( overlay ( text "3. Pirámides de Egipto " 16 "black" )      ( rectangle 250 30 "outline" "black" ) )
           ( overlay ( text "4. Gran Muralla China " 16 "black" )       ( rectangle 250 30 "outline" "black" ) )
           ( overlay ( text "5. Taj Mahal " 16 "black" )                ( rectangle 250 30 "outline" "black" ) )
           ( overlay ( text "6. Chichén Itzá " 16 "black" )             ( rectangle 250 30 "outline" "black" ) )
           ( overlay ( text "7. Coliseo Romano " 16 "black" )           ( rectangle 250 30 "outline" "black" ) )
           ( overlay ( text "8. Machu Picchu " 16 "black" )             ( rectangle 250 30 "outline" "black" ) )
           ( overlay ( text "9. Cristo Redentor " 16 "black" )          ( rectangle 250 30 "outline" "black" ) )
           ( overlay ( text "10. Ópera de Sydney " 16 "black" )         ( rectangle 250 30 "outline" "black" ) )
           ( overlay ( text "11. La Piedra del Peñol " 16 "black" )     ( rectangle 250 30 "outline" "black" ) )
           ( overlay ( text "12. Castillo San Felipe " 16 "black" )     ( rectangle 250 30 "outline" "black" ) )
           ( overlay ( text "13. Viaducto de Pereira" 16 "black" )      ( rectangle 250 30 "outline" "black" ) )
           ( overlay ( text "14. Acrópolis de Atenas " 16 "black" )     ( rectangle 250 30 "outline" "black" ) )
           ( overlay ( text "15. Torre de Pisa " 16 "black" )           ( rectangle 250 30 "outline" "black" ) )
           ( overlay ( text "16. Sagrada Familia " 16 "black" )         ( rectangle 250 30 "outline" "black" ) )
           ( overlay ( text "17. Ciudad de Petra " 16 "black" )         ( rectangle 250 30 "outline" "black" ) )
           ( overlay ( text "18. Burj Khalifa " 16 "black" )            ( rectangle 250 30 "outline" "black" ) )
   );end above
);end function

( define ( dibujar-pantalla radar ) ;Dibuja en pantalla lo que corresponde al estado del juego
   
   ( if ( string=? radar "GANASTE" );Si ya ganó imprime que ganó
        ( beside/align "top" 
                       foto 
                       ( above ( dibujar-opciones ) 
                               ( text "¡GANASTE!" 30 "blue" )
                       )
        )
        ;else
        ( if ( string=? radar "PERDISTE" );Si ya perdió imprime que perdió
             ( beside/align "top" 
                            foto 
                            ( above ( dibujar-opciones ) 
                                    ( text "¡PERDISTE!" 30 "red" )
                            )
             )
             ;else
             ( if ( char=? ( string-ref radar 0 ) #\P ); Si es P de primer caracter quiere decir que el juego está en pausa esperando que el usuario ingrese una opción 
                  ( beside/align "top"
                                 ( overlay ( text "¡ELIGE UNA OPCIÓN!" 30 "red" ) 
                                           ( apilar-cuadros ( substring radar 1 ) 0 foto )
                                 )
                                 ( dibujar-opciones )
                  );end beside
                  ;else
                  ( beside/align "top"                         ;Si está el radar normal, imprime los cuadros junto el botón
                                 ( place-image imagen-boton 
                                               300 
                                               550 
                                 ( apilar-cuadros radar 0 foto ) 
                                 )
                                 ( dibujar-opciones )
                  )
             );end if
        );end if
   );end if
);end function

( define ( calcular-vacios radar pos count );Calcula la cantidad de cuadros destapados que hay en el juego
   ( if ( < pos 100 )
        ( if ( char=? ( string-ref radar pos ) #\0 )
             ( calcular-vacios radar ( + pos 1 ) ( + count 1 ) )
             ;else
             ( calcular-vacios radar ( + pos 1 ) count )
        );end if
        ;else
        count
   );end if
);end function

( define ( changeString radar );Mira si la cantidad de vacios supera el límite para decir que perdió
   
   ( if ( or ( string=? radar "PERDISTE" ) ( string=? radar "GANASTE" ) );Si es así que siga igual
        radar
        ;else
        ( if ( char=? ( string-ref radar 0 ) #\P );Si es así que siga igual
             radar
             ;else
             ( if ( > ( calcular-vacios radar 0 0 ) 25 );Si supera el límite pierde el juego
                  "PERDISTE"
                  ;else
                  ( quitar-cuadro radar ( random 100 ) ) ; Si está el juego en ejecución y no ha superado el límite, se quita otro cuadro al azar
             );end if
        );end if
   );end if
);end function

( define ( quitar-cuadro radar pos ) ;Función que quita un cuadro aleatorio del juego en el string
   ( if ( char=? ( string-ref radar pos ) #\0 )
        ( quitar-cuadro radar ( random 100 ) )
        ;else
        ( string-append ( substring radar 0 pos ) 
                        "0" 
                        ( substring radar ( + pos 1 ) ) 
        )
   );end if
);end function
  
( define ( manejar-clic radar x y evento );Función que maneja los clics, detiene el juego cuando el jugador hace clic en el botón, y determina si la opción seleccionada es correcta o no
   ( if ( or ( string=? radar "PERDISTE" ) ( string=? radar "GANASTE" ) )
        radar
        ;else
        ( if ( string=? evento "button-down" ) 
             ( if ( char=? ( string-ref radar 0 ) #\P );Verifica si ya se detuvo el juego
                  ( if ( > x 600 )
                       ( if ( and ( >= y 0 ) ( < y 30 ) )   ( if ( = numero-azar 1 ) "GANASTE" "PERDISTE" )
                       ( if ( and ( >= y 30 ) ( < y 60 ) )  ( if ( = numero-azar 2 ) "GANASTE" "PERDISTE" )
                       ( if ( and ( >= y 60 ) ( < y 90 ) )  ( if ( = numero-azar 3 ) "GANASTE" "PERDISTE" )
                       ( if ( and ( >= y 90 ) ( < y 120 ) ) ( if ( = numero-azar 4 ) "GANASTE" "PERDISTE" )
                       ( if ( and ( >= y 120 ) ( < y 150 ) ) ( if ( = numero-azar 5 ) "GANASTE" "PERDISTE" )
                       ( if ( and ( >= y 150 ) ( < y 180 ) ) ( if ( = numero-azar 6 ) "GANASTE" "PERDISTE" )
                       ( if ( and ( >= y 180 ) ( < y 210 ) ) ( if ( = numero-azar 7 ) "GANASTE" "PERDISTE" )
                       ( if ( and ( >= y 210 ) ( < y 240 ) ) ( if ( = numero-azar 8 ) "GANASTE" "PERDISTE" )
                       ( if ( and ( >= y 240 ) ( < y 270 ) ) ( if ( = numero-azar 9 ) "GANASTE" "PERDISTE" )
                       ( if ( and ( >= y 270 ) ( < y 300 ) ) ( if ( = numero-azar 10 ) "GANASTE" "PERDISTE" )
                       ( if ( and ( >= y 300 ) ( < y 330 ) ) ( if ( = numero-azar 11 ) "GANASTE" "PERDISTE" )
                       ( if ( and ( >= y 330 ) ( < y 360 ) ) ( if ( = numero-azar 12 ) "GANASTE" "PERDISTE" )
                       ( if ( and ( >= y 360 ) ( < y 390 ) ) ( if ( = numero-azar 13 ) "GANASTE" "PERDISTE" )
                       ( if ( and ( >= y 390 ) ( < y 420 ) ) ( if ( = numero-azar 14 ) "GANASTE" "PERDISTE" )
                       ( if ( and ( >= y 420 ) ( < y 450 ) ) ( if ( = numero-azar 15 ) "GANASTE" "PERDISTE" )
                       ( if ( and ( >= y 450 ) ( < y 480 ) ) ( if ( = numero-azar 16 ) "GANASTE" "PERDISTE" )
                       ( if ( and ( >= y 480 ) ( < y 510 ) ) ( if ( = numero-azar 17 ) "GANASTE" "PERDISTE" )
                       ( if ( and ( >= y 510 ) ( < y 540 ) ) ( if ( = numero-azar 18 ) "GANASTE" "PERDISTE" )
                       radar ) ) ) ) ) ) ) ) ) ) ) ) ) ) ) ) ) ) 
                       ;else
                       radar
                  );end if
             ;else
                  ( if ( and ( > x 150 ) ( < x 440 ) ( > y 490 ) ( < y 600 ) ) ;verifica que el clic que hizo el usuario fue en el botón 
                       ( string-append "P" radar ) ;Agrega la P para pausar el juego, y la coloca al inicio del string
                       ;else
                       radar
                  );end if
             );end if
             ;else 
             radar
        );end if
   );end if
);end function

( big-bang ( make-string 100 #\1 )
   ( to-draw dibujar-pantalla )
   ( on-tick changeString 0.5 )
   ( on-mouse manejar-clic ) 
) ;Se hace la llamada con todas las funciones de dibujar, de tiempo y de clics