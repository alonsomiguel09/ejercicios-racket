#lang racket
( require 2htdp/image )
;MENÚ PRINCIPAL

( displayln "\n=========================================================" )
( displayln "      SISTEMA DE ANÁLISIS DE RESONANCIA MAGNÉTICA 3D     " )
( displayln "=========================================================" )
( displayln "Este programa analiza una simulación de 100 fotografías" )
( displayln "médicas para detectar puntos y líneas sospechosas de tumor," )
( displayln "evaluando los niveles de gris en un entorno tridimensional." )
( displayln "---------------------------------------------------------" )
( define ( mostrar-menu );Función que se encarga de mostrar todas las funciones del menú
   ( begin
      ( displayln "Menú de opciones:" )
      ( displayln "0 - Finalizar el programa" )
      ( displayln "1 - Analizar punto (x, y, z)" )
      ( displayln "2 - Analizar plano (z)" )
      ( displayln "3 - Mostrar informe de todos los planos con puntos y líneas sospechosas" )
      ( display "\nSeleccione una opción: " )
      
      ; Aquí lee lo que escribe el usuario y se lo manda a la función que procesa
      ( ejecutar-opcion ( read ) )
   );end begin
);end function


( define ( ejecutar-opcion opcion );Función que procesa la opción seleccionada por el usuario, y la envía al ejercicio correspondiente
   
   ( if ( = opcion 0 ); Verifica si la opcion es 0
        ( display "\nFinalizando el programa... ¡Hasta pronto!" )
        ; else
        ( if ( = opcion 1 ); Verifica si la opcion es 1
             [ arrancar-opcion1 ]
             ;else
             ( if ( = opcion 2 ); Verifica si la opcion es 2
                  { arrancar-opcion2 }
                  ;else
                  ( if ( = opcion 3 ); Verifica si la opcion es 3
                       ( arrancar-opcion3 )
                       ( begin
                          ( displayln "\nHa ocurrido un error, por favor seleccione una opción correcta\n" )
                          ( mostrar-menu )
                       );end begin
                  );end begin
             );end if 
        ); end if
  );end if
) ;end function

;FUNCIONES PRINCIPALES

( define ( bigString radar number count  );Función que simula cada tonalidad de un pixel en la escala de grices y lo identifica como un caracter, creando un string de 10000 caracteres
   ( if ( <= count 10000 )
        ( if ( and ( >= count 2000 ) ( <= count 8000 ) )
             ( bigString ( string-append radar ( string ( integer->char number ) ) ) ( random 20 43 )( + count 1 ) )
             ( bigString ( string-append radar ( string ( integer->char number ) ) )( random 256 )( + count 1 ) )
        );end if
        
        ;else
        radar
   );end if
);end if

( define ( en-rango? char );Analiza un pixel y verifica si es sospechosos
   ( if ( and ( >= ( char->integer char ) 20 )( <= ( char->integer char ) 40 ) ) 
             #t
             #f
   )
)

( define ( sospechoso-horizontal? radar pos ) ; Función que verifica que el punto principal y los del lado sean sospechosos
   ( if ( and ( en-rango? ( string-ref radar pos ) )
              ( en-rango? ( string-ref radar ( - pos 1 ) ) )
              ( en-rango? ( string-ref radar ( + pos 1 ) ) )
         )
        #t
        ;else
        #f
   );end if
);end function

( define ( sospechoso-plano? radar pos ) ;Verifica si los puntos aledaños al punto principal en un plano o en una hoja, son sospechosos
   
   ( if ( and ( sospechoso-horizontal? radar ( - pos 100 ) ) ; Evalúa los 3 puntos de la fila de arriba
              ( sospechoso-horizontal? radar pos )           ; Evalúa los 3 puntos de la fila del centro
              ( sospechoso-horizontal? radar ( + pos 100 ) ) ; Evalúa los 3 puntos de la fila de abajo
         )
         #t
         ;else
         #f
   );end if
);end function

( define ( es-tumor? radar-arriba radar-centro radar-abajo pos );Función que utilizando un plano 3D verifica si existe un punto sospechoso para tumor
   ( if ( and ( sospechoso-plano? radar-arriba pos )
              ( sospechoso-plano? radar-centro pos )
              ( sospechoso-plano? radar-abajo pos )
        )
       #t
       ;else
       #f
   );end if
);end function

( define ( crear-plano );Función que genera un plano con valores aleatorios
   ( bigString "" ( random 256 ) 1 )
);end function

( define ( generar-planos plano z );Función que genera los 100 planos
   ( if ( > z 100 )
        plano
        ;else
        ( generar-planos ( string-append plano ( crear-plano ) ) ( + z 1 ) )
   );end if
);end function

( define PLANOS ( generar-planos "" 1 ) );Identificador que guarda los pixeles en caracteres, de todas las imágenes

( define ( extraer-plano z );Función que extrae el plano z que se necesite en el momento
   ( if ( or ( < z 1 ) ( > z 100 ) )
        ( make-string 10000 #\A ) ; Si se sale del límite, devuelve un plano vacío
        ( substring PLANOS ( * ( - z 1 ) 10000 ) ( * z 10000 ) )
   );end if
);end function

;FUNCIONES EN CASO DE ELEGIR LA OPCIÓN 1

; 1. FUNCIONES DE DIBUJO 

( define ( crear-celda valor color-fondo );Función que crea una celda, y ubica el valor correspondiente en la escala de grises
   
   ( overlay ( text ( if ( number? valor ) ( number->string valor ) valor ) 13 "black" )
             ( square 32 "solid" color-fondo )
             ( square 32 "outline" "black" )
   )
);end function

( define ( crear-rotulo texto color-texto );Función que posiciona los valores en x y y
   ( overlay ( text texto 13 color-texto )
             ( rectangle 32 32 "solid" "transparent" ) )
)

( define ( crear-cuadricula hx1 hx2 hx3 hy1 hy2 hy3 cx2 cy2 v1 v2 v3 v4 v5 v6 v7 v8 v9 color-centro );Función que crea la cuadrícula con los colores correspondientes
   ( above
      ( beside ( crear-rotulo "" "black" ) ( crear-rotulo hx1 "black" ) ( crear-rotulo hx2 cx2 ) ( crear-rotulo hx3 "black" ) )
      ( beside ( crear-rotulo hy1 "black" ) ( crear-celda v1 "transparent" ) ( crear-celda v2 "transparent" ) ( crear-celda v3 "transparent" ) )
      ( beside ( crear-rotulo hy2 cy2 )   ( crear-celda v4 "transparent" ) ( crear-celda v5 color-centro ) ( crear-celda v6 "transparent" ) )
      ( beside ( crear-rotulo hy3 "black" ) ( crear-celda v7 "transparent" ) ( crear-celda v8 "transparent" ) ( crear-celda v9 "transparent" ) )
   )
);end function

( define ( crear-grafica-ejes cuadricula );Función que posiciona las flechas junto con la X y la Y
   ( define flecha-x ( beside ( rectangle 160 5 "solid" "black" ) ( rotate -90 ( triangle 12 "solid" "black" ) ) ) );Flecha que indica el camino de la X en el plano
   ( define flecha-y ( above ( rectangle 5 180 "solid" "black" ) ( rotate 180 ( triangle 12 "solid" "black" ) ) ) ); Flecha que indica el camino de la Y en el plano
   
   ( place-image ( text "X" 18 "black" ) 215 20
   ( place-image ( text "Y" 18 "black" ) 20 240
   ( place-image flecha-x 115 20
   ( place-image flecha-y 20 130
   ( place-image cuadricula 125 130
                 ( rectangle 230 260 "solid" "transparent" ) ) ) ) ) )
)

( define ( dibujar-plano z x y nombre-plano v1 v2 v3 v4 v5 v6 v7 v8 v9 es-centro? mensaje-final );Función que dibuja la hoja y entrega los valores correspondientes para su impresión
   ( define txt-hx1 ( if es-centro? ( number->string ( - x 1 ) ) "x-1" ) )
   ( define txt-hx2 ( if es-centro? ( number->string x ) "x" ) )
   ( define txt-hx3 ( if es-centro? ( number->string ( + x 1 ) ) "x+1" ) )
   ( define txt-hy1 ( if es-centro? ( number->string ( - y 1 ) ) "y-1" ) )
   ( define txt-hy2 ( if es-centro? ( number->string y ) "y" ) )
   ( define txt-hy3 ( if es-centro? ( number->string ( + y 1 ) ) "y+1" ) )
   ;Colores para X,Y, Z
   ( define color-hx2 ( if es-centro? "blue" "black" ) )
   ( define color-hy2 ( if es-centro? "purple" "black" ) )
   ( define color-centro ( if es-centro? "red" "transparent" ) )
   ;Cuadrícula con sus ejes
   ( define cuadricula ( crear-cuadricula txt-hx1 txt-hx2 txt-hx3 txt-hy1 txt-hy2 txt-hy3 color-hx2 color-hy2 v1 v2 v3 v4 v5 v6 v7 v8 v9 color-centro ) )
   ( define grafica-ejes ( crear-grafica-ejes cuadricula ) )
   ;Base para las cuadrículas
   ( define base-dibujo ( place-image grafica-ejes 120 160 ( rectangle 240 340 "solid" "transparent" ) ) )
   ;Número de plano, situado debajo de las gráficas
   ( define txt-z ( text ( string-append "Plano en Z (hoja) = " ( number->string z ) ) 12 "black" ) )
   ( define txt-nom ( text nombre-plano 12 "black" ) )
   ;Título, en el que aparece las posiciones tomadas para evaluar
   ( define titulo-centro 
      ( beside ( text " Punto(x,y,z) = " 13 "black" )
               ( text ( number->string x ) 13 "blue" ) ( text "," 13 "black" )
               ( text ( number->string y ) 13 "purple" ) ( text "," 13 "black" )
               ( text ( number->string z ) 13 "red" )
      )
   );end function
               
   ( if es-centro? ;Entrega el mensaje de a qué plano se está imprimiendo
        ( place-image ( text mensaje-final 13 "black" ) 120 325 
        ( place-image txt-z 120 295
        ( place-image titulo-centro 120 15
                      base-dibujo ) ) )
        ( place-image txt-nom 120 320
        ( place-image txt-z 120 295
                      base-dibujo ) )
   );end if
);end function

( define ( mostrar-tres-planos x y z mensaje-final 
                               v1 v2 v3 v4 v5 v6 v7 v8 v9 
                               c1 c2 c3 c4 c5 c6 c7 c8 c9 
                               s1 s2 s3 s4 s5 s6 s7 s8 s9 ); Función que entrega los parametros para los 3 planos
   ( beside
      ( dibujar-plano ( - z 1 ) x y "Plano inferior" v1 v2 v3 v4 v5 v6 v7 v8 v9 #f "" ); Entrega lo que se debe dibujar en el plano inferior
      ( rectangle 10 1 "solid" "transparent" )
      ( dibujar-plano z x y "Plano central" c1 c2 c3 c4 c5 c6 c7 c8 c9 #t mensaje-final ); Entrega lo que se debe dibujar en el plano central
      ( rectangle 10 1 "solid" "transparent" )
      ( dibujar-plano ( + z 1 ) x y "Plano superior" s1 s2 s3 s4 s5 s6 s7 s8 s9 #f "" ); Entrega lo que se debe dibujar en superior
   )
);end if


; 2. CONEXIÓN LA MATEMÁTICA Y EL DIBUJO


( define ( extraer-valor radar pos-exacta ); Función que extrae la tonalidad de gris que representa el caracter
   ( char->integer ( string-ref radar pos-exacta ) )
)

( define ( procesar-auxiliar radar-inf radar-cen radar-sup x y z pos );Función que evalúa los puntos de los planos, los envía a imprimir y verifica si es o no, un punto sospechosos
   ( mostrar-tres-planos 
      
      x y z 
      
      
      ; Se evalúa la matemática aquí y se le manda un TEXTO a la gráfica.
      ( if ( es-tumor? radar-inf radar-cen radar-sup pos )
           "PUNTO SOSPECHOSO"
           "PUNTO NO SOSPECHOSO"
      );end if
      
      ; PLANO INFERIOR
      ( extraer-valor radar-inf ( - pos 101 ) ) 
      ( extraer-valor radar-inf ( - pos 100 ) ) 
      ( extraer-valor radar-inf ( - pos 99  ) ) 
      ( extraer-valor radar-inf ( - pos 1   ) ) 
      ( extraer-valor radar-inf     pos       ) 
      ( extraer-valor radar-inf ( + pos 1   ) ) 
      ( extraer-valor radar-inf ( + pos 99  ) ) 
      ( extraer-valor radar-inf ( + pos 100 ) ) 
      ( extraer-valor radar-inf ( + pos 101 ) ) 
      
      ; PLANO CENTRAL 
      ( extraer-valor radar-cen ( - pos 101 ) )
      ( extraer-valor radar-cen ( - pos 100 ) )
      ( extraer-valor radar-cen ( - pos 99  ) )
      ( extraer-valor radar-cen ( - pos 1   ) )
      ( extraer-valor radar-cen     pos       ) 
      ( extraer-valor radar-cen ( + pos 1   ) )
      ( extraer-valor radar-cen ( + pos 99  ) )
      ( extraer-valor radar-cen ( + pos 100 ) )
      ( extraer-valor radar-cen ( + pos 101 ) )
      
      ; PLANO SUPERIOR
      ( extraer-valor radar-sup ( - pos 101 ) )
      ( extraer-valor radar-sup ( - pos 100 ) )
      ( extraer-valor radar-sup ( - pos 99  ) )
      ( extraer-valor radar-sup ( - pos 1   ) )
      ( extraer-valor radar-sup     pos       ) 
      ( extraer-valor radar-sup ( + pos 1   ) )
      ( extraer-valor radar-sup ( + pos 99  ) )
      ( extraer-valor radar-sup ( + pos 100 ) )
      ( extraer-valor radar-sup ( + pos 101 ) )
   );end mostrar-tres-planos
);end function

( define ( procesar-e-imprimir-punto radar-inf radar-cen radar-sup x y z );Función que envía los planos, junto con la posicion exacta del punto a investigar
   ( procesar-auxiliar radar-inf 
                       radar-cen 
                       radar-sup 
                       x 
                       y 
                       z 
                      ( + ( * y 100 ) x ) ; Aquí se calcula la posición exacta una sola vez
   )
);End function

( define ( arrancar-opcion1 );Función que comienza a pedir en cadena los valores que el usuario quiere ingresar y que debe cumplir con unos límites
   ( begin
      ( display "Por favor ingrese el valor que le quiere asignar a x: " )
      ( pedir-y ( read ) )
   )
);
( define ( pedir-y x );Le pide al usuario posición Y deseada
   ( begin
      ( display "Por favor ingrese el valor que le quiere asignar a y: " )
      ( pedir-z x ( read ) )
   )
);end function

( define ( pedir-z x y );Le pide al usuario posición Z deseada
   ( begin
      ( display "Por favor ingrese el valor que le quiere asignar a z: " )
      ( ejecutar-programa1 x y ( read ) )
   )
);end function

( define ( ejecutar-programa1 x y z );Función que verifica si lo ingresado por el usuario si es posible analizarlo
   ( if ( and ( >= x 1 ) ( <= x 98 )
              ( >= y 1 ) ( <= y 98 )
              ( >= z 1 ) ( <= z 98 ) )
        
        ( begin
           ( displayln "\nGenerando imágenes y calculando..." )
           ( print ( procesar-e-imprimir-punto ( extraer-plano ( - z 1 ) ) 
                                               ( extraer-plano z ) 
                                               ( extraer-plano ( + z 1 ) ) 
                                               x 
                                               y 
                                               z )
           );end print
           ( newline)
           (displayln "--------------------------------------------------------------------")
           (displayln "Punto ( x, y, z,) analizados. Presiona ENTER para volver al menú...\n")
           (read-line) 
           (read-line) 
           (mostrar-menu) 
           )
        ;else
        ( begin
           
           ( displayln "\n¡Error! Las coordenadas salen del rango permitido." )
           ( displayln "X, Y y Z deben estar entre 1 y 98. Intentemos de nuevo...\n" )
           ( arrancar-opcion1 )
        );end begin
   );end if
);end function

; FUNCIONES EN CASO DE ELEGIR LA OPCIÓN 2

( define ( escaner2 radar-arriba radar-centro radar-abajo pos lineas consecutivos radar-new );Función que hace como un escaner analizando si hay líneas sospechosas
   ( if ( <= pos 9898 )
        ( if ( es-tumor? radar-arriba radar-centro radar-abajo pos )
             ;Caso 1: sí es tumor
             
             ( if ( = ( remainder pos 100 ) 98 )
                  ; Llegó al borde.
                  ( if ( = lineas 1 )
                       ( escaner2 radar-arriba radar-centro radar-abajo ( + pos 3 ) 0 0 ( change-radar radar-new pos 1 ) )
                       ;else 
                       ( if ( = ( + consecutivos 1 ) 3 )
                            ( escaner2 radar-arriba radar-centro radar-abajo ( + pos 3 ) 0 0 ( change-radar radar-new pos 3 ) )
                            ( escaner2 radar-arriba radar-centro radar-abajo ( + pos 3 ) 0 0 radar-new )
                       );end if
                  );end if 
                  ;else: No es el borde.
                  ( if ( = lineas 1 )
                       ( escaner2 radar-arriba radar-centro radar-abajo ( + pos 1 )  lineas ( + consecutivos 1 ) ( change-radar radar-new pos 1 ) )
                       ;else
                       ( if ( = ( + consecutivos 1 ) 3 )
                            ( escaner2 radar-arriba radar-centro radar-abajo ( + pos 1 )  ( + lineas 1 ) ( + consecutivos 1 ) ( change-radar radar-new pos 3 ) )
                            ;else
                            ( escaner2 radar-arriba radar-centro radar-abajo ( + pos 1 ) 0 ( + consecutivos 1 ) radar-new  )
                       );end if
                 );end if
             ); end if
                       
             ;else: Caso 2: no es tumor
             ( if ( = ( remainder pos 100 ) 98 )
                  ( escaner2 radar-arriba radar-centro radar-abajo ( + pos 3 ) 0 0 radar-new )
                  ;else
                  ( escaner2 radar-arriba radar-centro radar-abajo ( + pos 1 ) 0 0 radar-new )
             );end if 
        );end if
        ;else 
        radar-new
   );end if 
);end function

( define ( create-radar );Función que crea radar con 10000 espacios
   ( make-string 10000 #\space )
)
( define ( change-radar radar pos cantidad );Función que resibe la cantidad de asteriscos que quiere poner, para remplazar los espacios
   ( string-append ( substring radar 0 ( + ( - pos cantidad ) 1 ) )
                   ( make-string cantidad #\* )
                   ( substring radar ( + pos 1 ) )
   )
);end function


; GRÁFICOS PARA EJERCICIO 2 

; 1. Evalúa un solo carácter (Blanco = Sano, Verde oscuro = Tumor, con borde negro)
( define ( dibujar-pixel caracter )
   ( if ( char=? caracter #\* );Evalúa si el caracter entregado es un asterisco
        ( overlay ( rectangle 8 8 "outline" "black" ) ( rectangle 8 8 "solid" "darkgreen" ) )
        ;else
        ( overlay ( rectangle 8 8 "outline" "black" ) ( rectangle 8 8 "solid" "white" ) )
   );end if     
);end function

; 2. Genera una fila recursivamente
( define ( dibujar-fila radar pos columna )
   ( if ( = columna 100 )
        empty-image
        ;else
        ( beside ( dibujar-pixel ( string-ref radar pos ) )
                 ( dibujar-fila radar ( + pos 1 ) ( + columna 1 ) )
        )
   );end if
);end function

; 3. Genera las 100 filas (Mide exactamente 400x400)
( define ( dibujar-matriz radar pos fila )
   ( if ( = fila 100 )
        empty-image
        ;else
        ( above ( dibujar-fila radar pos 0 )
                ( dibujar-matriz radar ( + pos 100 ) ( + fila 1 ) )
        )
   );end if
);end function


; 4. COORDENADAS EXACTAS (NÚMEROS Y EJES)


; A. Dibuja los números del Eje X saltando de 10 en 10 ( de 40 en 40, que es la multiplicacion del tamaño de cada pixel, con la continuidad del eje x )

( define ( agregar-numeros-x col img )
   ( if ( > col 90 )
        ( place-image ( text "99" 10 "black" ) ( + 40 ( * 99 8 ) 4 ) 30 img );Varía la pósición en X
        ;else
        ( agregar-numeros-x ( + col 10 )
                            ( place-image ( text ( number->string col ) 10 "black" )
                                          ( + 40 ( * col 8 ) 4 ) 30 
                                          img
                            )
        )
   );end if
);end function

; B. Dibuja los números del Eje Y saltando de 10 en 10
( define ( agregar-numeros-y fila img )
   ( if ( > fila 90 )
        ( place-image ( text "99" 10 "black" ) 25 ( + 40 ( * 99 8 ) 4 ) img );Varía la pósición en Y
        ( agregar-numeros-y ( + fila 10 )
                            ( place-image ( text ( number->string fila ) 10 "black" )
                                          25 ( + 40 ( * fila 8 ) 4 )
                                          img
                            )
        )
   );end if
);end function

; 5.FINAL EN CAPAS 

; Capa 1: El lienzo vacío con la matriz en el centro (Posición 240, 240)
( define ( base-con-matriz radar )
   ( place-image ( dibujar-matriz radar 0 0 ) 440 440 ( rectangle 880 880 "solid" "transparent" ) )
);end function

; Capa 2: Agregamos los números de X
( define ( capa-num-x radar )
   ( agregar-numeros-x 0 ( base-con-matriz radar ) )
);end function

; Capa 3: Agregamos los números de Y
( define ( capa-num-y radar )
   ( agregar-numeros-y 0 ( capa-num-x radar ) )
);end function

; Capa 4: Flecha X (Línea, triángulo y letra)
( define ( capa-flecha-x radar )
   ( place-image ( text "X" 14 "red" ) 860 15
      ( place-image ( rotate -90 ( triangle 8 "solid" "red" ) ) 844 15 ;Rota el triángulo, que es la punta de la flecha
         ( place-image ( rectangle 800 2 "solid" "red" ) 440 15
            ( capa-num-y radar );Llamada a los puntos en Y
         )
      )
   )
);end function

; Capa 5: La Flecha Y (Línea, triángulo y letra)
( define ( capa-flecha-y radar )
   ( place-image ( text "Y" 14 "red" ) 10 860
      ( place-image ( rotate 180 ( triangle 8 "solid" "red" ) ) 10 844 ;Rota el triángulo, que es la punta de la flecha
         ( place-image ( rectangle 2 800 "solid" "red" ) 10 440
            ( capa-flecha-x radar );Llamada a la flecha X
         )
      )
   )
);end function

; 6. FUNCIÓN PRINCIPAL

( define ( imprimir-fotografia radar z )
   ( above
      ( text ( string-append "Fotografía en el plano Z = " ( number->string z ) ) 16 "black" )
      ( rectangle 10 10 "solid" "transparent" )
      ( capa-flecha-y radar ) ; Se llama a la última capa que contiene todas las anteriores
   )
)
( define ( arrancar-opcion2 );Función que llama en cadena a las funciones matemáticas y de dibujo, y comienza pidiendo el valor de Z
   ( display "\nPor favor ingrese el valor que le quiere asignar a z : " )
   ( verificar-respuesta ( read ) )
)
( define ( verificar-respuesta z );Función que verifica que Z cumpla con los límites necesarios
   ( if ( and ( <= z 98 ) ( >= z 1 ) )
        ( begin
           ( newline )
           ( displayln "Generando cuadrículas y calculando ...\n" )
           ( print ( imprimir-fotografia ( escaner2 ( extraer-plano ( - z 1 ) )  ( extraer-plano z )  ( extraer-plano ( + z 1 ) )  101 0 0 ( create-radar ) ) z ) );Le envía a imprimir fotografía los planos escaneados, y un radar limpio para las líneas
           ( newline )
           ( displayln "--------------------------------------------------------" )
           ( displayln "Plano z analizado. Presiona ENTER para volver al menú...\n" )
           ( read-line ) 
           ( read-line ) 
           ( mostrar-menu ) 
           
        )
        ; else
        [ begin
          ( displayln "\nError, el valor que ingresó no es válido." )
          ( displayln "Recuerde que el valor de z debe estar entre 1 y 98. Inténtelo de nuevo. " )
          ( arrancar-opcion2 )
        ]; end begin
   );end if
);end function

;FUNCIONES EN CASO DE ELEGIR LA OPCIÓN #3

( define ( escaner3 radar-arriba radar-centro radar-abajo pos count lineas consecutivos countII max-ps max-ps-z max-ls max-ls-z );Función que calcula la cantidad de puntos y líneas sospechosas que hay en un plano
   ( if ( <= pos 9898 )
        ( if ( es-tumor? radar-arriba radar-centro radar-abajo pos )
             ;Caso 1: sí es tumor
             ( if ( = ( remainder pos 100 ) 98 )
                  ; Llegó al borde.
                  ( if ( = ( + consecutivos 1 ) 3 )
                       ( escaner3 radar-arriba radar-centro radar-abajo ( + pos 3 ) ( + count 1 ) ( + lineas 1 ) 0 countII max-ps max-ps-z max-ls max-ls-z )
                       ( escaner3 radar-arriba radar-centro radar-abajo ( + pos 3 ) ( + count 1 ) lineas 0 countII max-ps max-ps-z max-ls max-ls-z )
                  );end if
                  ; No es el borde.
                  ( if ( = ( + consecutivos 1 ) 3 )
                       ( escaner3 radar-arriba radar-centro radar-abajo ( + pos 1 ) ( + count 1 ) ( + lineas 1 ) ( + consecutivos 1 ) countII max-ps max-ps-z max-ls max-ls-z)
                       ( escaner3 radar-arriba radar-centro radar-abajo ( + pos 1 ) ( + count 1 ) lineas ( + consecutivos 1 ) countII max-ps max-ps-z max-ls max-ls-z )
                  );end if
             );end if
             ;Caso 2: no es tumor
             ( if ( = ( remainder pos 100 ) 98 )
                  ( escaner3 radar-arriba radar-centro radar-abajo ( + pos 3 ) count lineas 0 countII max-ps max-ps-z max-ls max-ls-z )
                  ( escaner3 radar-arriba radar-centro radar-abajo ( + pos 1 ) count lineas 0 countII max-ps max-ps-z max-ls max-ls-z )
             );end if
        );end if
        ; ¡ARREGLO 1! Se quitó el (+ countII 1) y se deja solo countII para evitar el desfase
        ( ejecutar2 countII lineas count max-ps max-ps-z max-ls max-ls-z )
   );end if
);end function

( define ( ejecutar2 zValue ls ps max-ps max-ps-z max-ls max-ls-z );Función que entrega los planos al escaner, imprime la tabla con los valores y calcula cual plano es el mayor en PS y LS
   ( if ( <= zValue 98 )
        ( if ( = zValue 0 )
             ( above/align "left"
                (beside 
                 ;PRIMER COLUMNA
                 ( overlay/align "left" "middle" 
                                 ( text ( string-append "  " "Plano en Z(Fotografía)" ) 12 "black" ) 
                                 ( rectangle 300 20 "outline" "black" )
                 )
  
                 ;SEGUNDA COLUMNA
                 ( overlay/align "left" "middle" 
                                 (text ( string-append "  " "Líneas sospechosas x plano(foto)" ) 12 "black") 
                                 (rectangle 300 20 "outline" "black")
                 )
  
                 ;TERCER COLUMNA
                 ( overlay/align "left" "middle" 
                                 ( text ( string-append "  " "Puntos sospechosos por plano(foto)" ) 12 "black") 
                                 ( rectangle 300 20 "outline" "black" )
                 )
                );end beside
               ; ¡ARREGLO 2! Imprime la cabecera e inicia el escaneo del plano 1
               ( escaner3 ( extraer-plano 0 ) 
                          ( extraer-plano 1 ) 
                          ( extraer-plano 2 ) 
                          101 0 0 0 1 max-ps max-ps-z max-ls max-ls-z )
             );end above
             ;else
             ( above/align "left"
                ( beside 
                 ; PRIMER COLUMNA (PLANOS)
                 ( overlay/align "left" "middle" 
                                 ( text ( string-append "  " ( number->string zValue ) ) 12 "black" ) 
                                 ( rectangle 300 20 "outline" "black" )
                                 )
  
                 ; SEGUNDA COLUMNA (LÍNEAS SOSPECHOSAS)
                 ( overlay/align "left" "middle" 
                                 (text ( string-append "  " ( number->string ls ) ) 12 "black") 
                                 (rectangle 300 20 "outline" "black")
                                 )
  
                 ;TERCER COLUMNA (PUNTOS SOSPECHOSOS)
                 ( overlay/align "left" "middle" 
                                 ( text ( string-append "  " ( number->string ps ) ) 12 "black") 
                                 ( rectangle 300 20 "outline" "black" )
                 )
                );end beside
                ( if ( < zValue 98 )
                     ; Si no hemos llegado al final, escaneamos el siguiente
                     ( escaner3 ( extraer-plano zValue ) ( extraer-plano ( + zValue 1 ) ) ( extraer-plano ( + zValue 2 ) ) 101 0 0 0 ( + zValue 1 )
                                ( if ( > ps max-ps ) ps
                                                     max-ps )         ; Nuevo mayor de puntos
                                ( if ( > ps max-ps ) zValue
                                                     max-ps-z )   ; Plano del mayor de puntos
                                ( if ( > ls max-ls ) ls
                                                     max-ls )         ; Nuevo mayor de líneas
                                ( if ( > ls max-ls ) zValue
                                                     max-ls-z )  ; Plano del mayor de líneas
                     );end escaner3
                     ; Si llegamos a 98, pasamos al cierre final (99)
                     ( ejecutar2 99 0 0 
                                 ( if ( > ps max-ps ) ps max-ps ) 
                                 ( if ( > ps max-ps ) zValue max-ps-z )
                                 ( if ( > ls max-ls ) ls max-ls ) 
                                 ( if ( > ls max-ls ) zValue max-ls-z )
                     );end ejecutar2
                );end if
             );end above
        );end if
        ;else
      ( above/align "left"
           ( text "" 14 "white" )
           ( text ( string-append "El plano que más puntos sospechosos tiene es el : " ( number->string max-ps-z ) ) 14 "black" )
           ( text ( string-append "El plano que más líneas sospechosas tiene es el : " ( number->string max-ls-z ) ) 14 "black" )
      );end above
   );end if
);end function

(define (arrancar-opcion3) ;Función que da la orden de empezar con el informe y de que cuando acabe vuelva a aparecer el menú
  (begin
    (displayln "\nGenerando informe de líneas y puntos sospechos... esto puede tardar unos segundos, por favor espere.")
    (newline)
    
    ; Arranca en 0 para imprimir la cabecera primero
    ( print ( ejecutar2 0 0 0 0 0 0 0)) 
    
    ( newline)
    (displayln "-------------------------------------------------------")
    (displayln "Informe generado. Presiona ENTER para volver al menú...\n")
    (read-line) 
    (read-line) 
    (mostrar-menu) 
  );end begin
);end function


( mostrar-menu );Llamada a mostrar menú