#lang racket

( define selectNumber ( + ( * ( random 1 29 ) 30 ) 29 ) ); Aleatoriamente genera la salida del laberinto

( define ( spaces number count);Crea la cantidad de espacios deseados
   ( if ( <= count number )
        ( begin
           ( display #\space )
           ( spaces number ( + count 1 ) )
        )
        ;else
        ( void )
   )
)


( define ( ChangeRadar radar-actual char );Agrega caracteres a un radar vectorial creando uno nuevo
   ( vector-append
     radar-actual
     ( make-vector 1 char )
   )
)

( define ( firstLine number );Se imprime de forma recursiva la fila de arriba
   ( if ( <= number 32 )
        ( if ( or ( = number 32 ) ( = number 23 ) )
             ( begin
                ( display 2 )
                ( firstLine ( + number 1 ) )
             )
             ; else del if que revisa si la posición es 23 o 32 para imprimir el 2
             ( if ( = number 13 )
                  ( begin
                     ( display 1 )
                     ( firstLine ( + number 1 ) )
                  )
                  ; else del if que revisa si la posición es 13 para imprimir el 1
                  ( if ( = number 1 )
                       ( begin
                          ( spaces 14 1 )
                          ( firstLine ( + number 1 ) )
                       )
                       ; else del if que revisa si es el primer caracter para poner el margen
                       ( begin
                          ( display #\space )
                          ( firstLine ( + number 1 ) )
                       )
                  )
             )
        )
        ; else del if que comprueba si la posición pertenece a la cabecera (primeros 32 caracteres)
        ( void )
   )
)
( firstLine 1 )

( define ( secondLine number count );Se encarga de imprimir la segunda fila, que indican las columnas del laberinto
   ( if ( <= count 31 )
        ( if ( = count 0 )
             ( begin
                ( displayln #\space )
                ( spaces 14 1 )
                ( secondLine number ( + count 1 ) )
             )
             ; else del if que revisa si es el inicio, para hacer el salto de línea y ubicar los espacios
             ( if ( = count 1 )
                  ( begin
                     ( display #\space )
                     ( secondLine number ( + count 1 ) )
                     )
                  ; else del if que revisa si es el primer dígito, para imprimir un espacio inicial
                  ( if ( = number 9 )
                       ( begin
                          ( display number )
                          ( secondLine 0 ( + count 1 ) )
                       )
                       ; else del if que verifica si el dígito a imprimir llegó a 9 para reiniciarlo
                       ( begin
                          ( display number )
                          ( secondLine ( + number 1 ) ( + count 1 ) )
                       )
                  );end if
             );end if
        );end if
        ; else del if que comprueba si el contador aún no supera la columna 31
        ( void )
   );end if
);end function
( secondLine 0 0 )

( define ( bigString radar count number );Esta función genera los muros y los espacios en un vector de 900 carácteres, garantizando las probabilidades y espacios específicos
   
   ( if ( < count 900 ); if que controla que el vector generado no pase de los 900 caracteres totales
        
        ( if ( <= count 29 );if que revisa si la posición corresponde a la entrada del laberinto
             ( if ( or ( = count 1 ) ( = count 0 ) );if que verifica si la posición pertenece a la primera fila completa
                  ( bigString ( ChangeRadar radar #\space ) ( + count 1 ) ( random 4 ) )
                  ; else 
                  ( bigString ( ChangeRadar radar #\█ ) ( + count 1 ) ( random 4 ) )
             )
             ; else 
             ( if ( = count 30 );if que verifica si es el inicio exacto de la segunda fila
                  ( bigString ( ChangeRadar radar #\space ) ( + count 1 ) ( random 4 ) )
                  ; else 
                  ( if ( = ( remainder count 30 ) 0 ) ;if que revisa si la posición toca el borde izquierdo
                       ( bigString ( ChangeRadar radar #\█ ) ( + count 1 ) ( random 4 ) )
                       ; else 
                       ( if ( = count selectNumber );if que verifica si es exactamente la posición elegida para la salida
                            ( bigString ( ChangeRadar radar #\space ) ( + count 1 ) ( random 4 ) )
                            ; else
                            ( if ( = ( remainder ( + count 1 ) 30 ) 0 );if que revisa si la posición toca el borde derecho
                                 ( bigString ( ChangeRadar radar #\█ ) ( + count 1 ) ( random 4 ) )
                                 ; else
                                 ( if ( > count 870 );if que comprueba si la posición pertenece a la última fila del laberinto
                                      ( bigString ( ChangeRadar radar #\█ ) ( + count 1 ) ( random 4 ) )
                                      ; else 
                                      ( if ( = number 2 ); if que decide al azar si el espacio lleva un muro interno o no
                                           ( bigString ( ChangeRadar radar #\█ ) ( + count 1 ) ( random 4 ) )
                                           ; else 
                                           ( bigString ( ChangeRadar radar #\space ) ( + count 1 ) ( random 4 ) )
                                      );end if
                                 );end if
                            );end if
                       );end if
                  );end if
             );end if
        );end if
        ; else
    radar
   );end if
);end function


( define ( printVector vec pos posF );Función que imprime cada celda del vector, reemplaza la anterior printStr
   ( if ( < pos posF )
        ( begin
           ( display ( vector-ref vec pos ) )
           ( printVector vec ( + pos 1 ) posF )
        )
        ; else
        ( void )
   )
)

( define ( laberinto count radar pos );Función que entrega lo que se debe imprimir, indica el número de fila y además especifica la entrada y la salida
   
   ( if ( <= count 29 ); if que controla que el total de filas impresas no sea mayor a 29
        
        ( if ( = count 0 ); if que revisa si es la primera fila para añadir el texto de entrada
             ( begin
                ( newline )
                ( newline )
                ( printf "Entrada --> ~a  " count ) 
                ( printVector radar 0 30 )
                ( laberinto ( + count 1 ) radar ( + pos 30 ))
             );end begin
             ; else 
             ( begin
                ( newline )
                ( spaces 12 1 )
                ( if ( <= count 9 ); if que verifica si el número de fila tiene un solo dígito para alinear el texto
                     ( printf "~a  " count )
                     ; else 
                     ( printf "~a " count )
                );end if
                ( printVector radar ( - pos 30 ) pos )
                ( if ( = count ( - ( / ( + selectNumber 1 ) 30 ) 1 ) );if que revisa si esta es la fila exacta donde se generó la salida aleatoria
                     ( begin
                        ( display " --> salida" )
                        ( laberinto ( + count 1 ) radar ( + pos 30 ) )
                     )
                     ; else
                     ( laberinto ( + count 1 ) radar ( + pos 30 ) )
                );end if
             );end if
        );end if
        ; else
        ( void )
   );end if
);end function

;FUNCIONES PARA ENCONTRAR EL CAMINO PARA SALIR DEL LABERINTO

( define ( es-valido? radar pos ); Se considera una posición valida cuando hay un espacio
   ( if ( char=? ( vector-ref radar pos ) #\space )
        #t
        #f
   );end if
);end function

( define ( migajas radar pos );Función que deja el "*" en una posición de posible salida en un nuevo vector
   ( vector-append ( vector-copy radar 0 pos )
                   ( make-vector 1 #\* )
                   ( vector-copy radar ( + pos 1 ) )
   )
);end function

(define (buscar-salida radar pos);Función que mira todos los posibles caminos siguiendo la prioridad de seguir a la izquierda y arriba, esto en múltiples iteraciones
  ( if ( char=? ( vector-ref radar 31 ) #\█ );Verifica si hay algún muro obstaculizando la salida
       #f
       ;else
       
       (if (es-valido? radar pos)
           (if (= pos 0);if que verifica si ya se encontró la entrada
               (migajas radar pos) 
           
               (or 
              
              
                (buscar-salida (migajas radar pos) (- pos 1) ); Camino hacia la izquierda
              
              
                (buscar-salida (migajas radar pos) (- pos 30) ); Camino hacia arriba
              
              
                (buscar-salida (migajas radar pos) (+ pos 30) ); Camino hacia abajo
              
             
                (buscar-salida (migajas radar pos) (+ pos 1) ); Camino hacia la derecha
               );end or
           );end if
           #f
       );end if
       
  );end if
);end function

(define ( evaluar-solucion resultado-busqueda laberinto-original );Función que evalúa si el resultado de la busqueda fue correcto o no
  
   (if ( vector? resultado-busqueda );if que mira si el resultado de la busqueda es el vector o es un booleano
       ( begin
          ( laberinto 0 resultado-busqueda 30 )
          ( displayln "\n\n\n¡Laberinto resuelto con éxito!" )
       )
       ;else
       ( begin
          ; Si falla, se imprime el mapa original
          ( laberinto 0 laberinto-original 30)
          ( displayln "\n\n\n¡El laberinto no tiene solución! Generó demasiados muros." )
       )
   );end if
);end function


(define radar-generado (bigString #() 0 (random 4) ) );Se genera el laberinto inicializando un vector vacío: #()

(define intento-solucion ( buscar-salida radar-generado selectNumber ) ); Se intenta buscar la salida usando ese laberinto guardado

(evaluar-solucion intento-solucion radar-generado); Evalua pasándole AMBAS cosas: el intento y el mapa original