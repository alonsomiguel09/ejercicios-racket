#lang racket

;Salvedad: en caso de ingresar en identificación, puntos o comas, no aseguramos los resultados

( define encabezado
  #("ID" "Nombre" "1er Apellido" "2do Apellido" "Cargo" "Área" "Salario" "Ingreso" "Activo" "CC" )
)

( define anchos #(10 12 12 12 22 17 10 10 6 11 )
)

;Ruta del archivo de persistencia
( define ruta
  ( build-path ( current-directory ) "ferrary_datos.dat" )
)

;Funciones de persistencia
( define ( guardar-datos matriz )
  ( call-with-output-file ruta
    ( lambda ( puerto )
      ( write matriz puerto ) )
    #:exists 'replace )
)
( define ( cargar-datos )
  ( if ( file-exists? ruta )
       ( call-with-input-file ruta read )
       datos )
)

;Funciones que ayudan para repetir texto y espacios
( define ( repetir texto veces )
   ( if ( = veces 0 )
        ""
        ( string-append texto ( repetir texto ( - veces 1 ) ) )
   )
)
( define ( espacios veces )
   ( repetir " " veces )
)
( define ( ajustar texto ancho )
   ( if ( > ( string-length ( format "~a" texto ) ) ancho )
        ( substring ( format "~a" texto ) 0 ancho )
        ( string-append
          ( format "~a" texto )
          ( espacios ( - ancho ( string-length ( format "~a" texto ) ) ) )
        )
   )
)

;Lineas separadoras
( define ( lineas anchos count )
   ( if ( = count ( vector-length anchos ) )
        "+"
        ( string-append
          "+"
          ( repetir "-" ( + ( vector-ref anchos count ) 2 ) )
          ( lineas anchos ( + count 1 ) )
        )
   )
)

;Creador de filas
( define ( filas anchos vec count )
   ( if ( = count ( vector-length vec ) )
        "|"
        ( string-append
          "| "
          ( ajustar ( vector-ref vec count ) ( vector-ref anchos count ) )
          " "
          ( filas anchos vec ( + count 1 ) )
        )
   )
)

;Creador de matriz
( define ( dibujar-filas matriz count )
   ( if ( = count ( vector-length matriz ) )
        ""
        ( string-append
          ( filas anchos ( vector-ref matriz count ) 0 ) "\n"
          ( lineas anchos 0 )"\n"
          ( dibujar-filas matriz ( + count 1 ) )
        )
   )
)
( define ( dibujar-tabla matriz )
   ( string-append
     ( lineas anchos 0 ) "\n"
     ( filas anchos encabezado 0 )"\n"
     ( lineas anchos 0 ) "\n"
     ( dibujar-filas matriz 0 )
   )
)

( define ( agregar fila matriz )
  ( vector-append matriz ( vector fila ) )
)

;Seed data — solo se usa si no existe el archivo de persistencia
( define datos
  ( vector
   #( 1010 "Mario" "Ferrari" "Rossi" "Director General" "Dirección" 15000.7 "2026-01-01" "True" 16015 )
   #( 2020 "Elena" "Gómez" "Ruiz" "Ingeniera Calidad" "Calidad" 4500.8 "2018-05-20" "True" 6525 )
   #( 3030 "Juan" "Pérez" "López" "Operario Soldadura" "Producción" 2200.3 "2025-09-12" "True" 5234 )
   #( 4040 "Sofia" "Martínez" "Castro" "Pintora Especialista" "Acabado" 2800.6 "2026-02-15" "True" 6845 )
   #( 5050 "Roberto" "Pérez" "García" "Analista Logística" "Suministros" 3100.8 "2019-11-30" "True" 8157 )
   #( 6060 "Lucia" "Fernández" "Blanco" "Técnica Robótica" "Mantenimiento" 3900.6 "2023-06-01" "True" 9965 )
  )
)

( define ( calcular-cc vec )
   ( + ( vector-ref vec 0 )
       ( remainder ( string-length ( vector-ref vec 1 ) ) ( string-length ( vector-ref vec 4 ) ) )
       ( exact-truncate ( vector-ref vec 6 ) )
   )
)

( define ( mostrar-menu matriz )
 ( display "
Menú de Operaciones
==========================================================
FERRARY BUILDING CO. - HR SYSTEM v3.0
==========================================================
[A] Registrar nuevo empleado (Create)
[B] Buscar por ID (Read)
[C] Buscar por Nombre (Read)
[D] Buscar por Primer Apellido (Read)
[E] Buscar por Nombre y Primer Apellido (Read)
[F] Actualizar salario por ID (Update)
[G] Baja lógica por ID (Delete)
[H] Listado de Empleados ACTIVOS
[I] Listado de Empleados INACTIVOS
[J] AUDITORÍA: Validar integridad de registros
[X] Salir del Sistema
Seleccione una opción: " )
( verificar-opciones ( read ) matriz )
)

( define ( verificar-opciones opcion matriz )
   ( if ( or ( string=? ( format "~a" opcion ) "A" )( string=? ( format "~a" opcion ) "a" ) )
        ( arrancar-opcion1 matriz )
        ( if ( or ( string=? ( format "~a" opcion ) "B" )( string=? ( format "~a" opcion ) "b" ) )
             ( arrancar-opcion2 matriz )
             ( if ( or ( string=? ( format "~a" opcion ) "C" )( string=? ( format "~a" opcion ) "c" ) )
                  ( arrancar-opcion3 matriz )
                  ( if ( or ( string=? ( format "~a" opcion ) "D" )( string=? ( format "~a" opcion ) "d" ) )
                       ( arrancar-opcion4 matriz )
                       ( if ( or ( string=? ( format "~a" opcion ) "E" )( string=? ( format "~a" opcion ) "e" ) )
                            ( arrancar-opcion5 matriz )
                            ( if ( or ( string=? ( format "~a" opcion ) "F" )( string=? ( format "~a" opcion ) "f" ) )
                                 ( arrancar-opcion6 matriz )
                                 ( if ( or ( string=? ( format "~a" opcion ) "G" )( string=? ( format "~a" opcion ) "g" ) )
                                      ( arrancar-opcion7 matriz )
                                      ( if ( or ( string=? ( format "~a" opcion ) "H" )( string=? ( format "~a" opcion ) "h" ) )
                                           ( arrancar-opcion8 matriz )
                                           ( if ( or ( string=? ( format "~a" opcion ) "I" )( string=? ( format "~a" opcion ) "i" ) )
                                                ( arrancar-opcion9 matriz )
                                                ( if ( or ( string=? ( format "~a" opcion ) "J" )( string=? ( format "~a" opcion ) "j" ) )
                                                     ( arrancar-opcion10 matriz )
                                                     ( if ( or ( string=? ( format "~a" opcion ) "X" )( string=? ( format "~a" opcion ) "x" ) )
                                                          ( begin
                                                             ( guardar-datos matriz )
                                                             ( displayln "\nFinalizando programa, hasta pronto..." )
                                                          )
                                                          ( begin
                                                             ( display "\nPor favor seleccione una opción correcta, para volver a menú, presione ENTER...")
                                                             ( read-line )
                                                             ( read-line )
                                                             ( mostrar-menu matriz )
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

;Funciones para opción A
( define ( arrancar-opcion1 matriz )
   ( displayln "Por favor ingrese los datos solicitados:\n" )
   ( display "\nIngrese el número de identificación, sin comas y/o puntos: " )
   ( define id ( pedir-id ( read ) ) )
   ( display "\nIngrese el nombre: " )
   ( define nombre ( format "~a" ( read ) ) )
   ( display "\nIngrese el primer apellido: " )
   ( define 1erAp ( format "~a" ( read ) ) )
   ( display "\nIngrese el segundo apellido: " )
   ( define 2doAp ( format "~a" ( read ) ) )
   ( display "\nIngrese el puesto: " )
   ( define puesto ( format "~a" ( read ) ) )
   ( display "\nIngrese el Área: " )
   ( define area ( format "~a" ( read ) ) )
   ( display "\nIngrese el salario: " )
   ( define salario ( pedir-salario ( read ) ) )
   ( define ingreso ( pedir-fecha ) )
   ( display "\nInformación almacenada. Presiona ENTER para volver al menú...\n" )
   ( read-line )
   ( read-line )
   ( mostrar-menu ( agregar ( vector id nombre 1erAp 2doAp puesto area salario ingreso "True"
                                     ( calcular-cc ( vector id nombre 1erAp 2doAp puesto area salario ) )
                            )
                            matriz
                  )
   )
)

( define ( pedir-id dato )
   ( if ( number? dato )
        dato
        ( begin
           ( displayln "Error, por favor ingrese el número de identificación, y no ponga puntos, o comas: " )
           ( pedir-id ( read ) )
        )
   )
)
( define ( pedir-salario dato )
   ( if ( number? dato )
        dato
        ( begin
           ( displayln "Error, por favor ingrese el salario en números: " )
           ( pedir-salario ( read ) )
        )
   )
)
( define ( pedir-fecha )
  ( display "\nIngrese la fecha de ingreso (AAAA-MM-DD): " )
  ( define entrada ( format "~a" ( read ) ) )
  ( if ( and ( = ( string-length entrada ) 10 )
             ( string=? ( substring entrada 4 5 ) "-" )
             ( string=? ( substring entrada 7 8 ) "-" )
             ( number? ( string->number ( substring entrada 0 4 ) ) )
             ( number? ( string->number ( substring entrada 5 7 ) ) )
             ( number? ( string->number ( substring entrada 8 10 ) ) ) )
       entrada
       ( begin
          ( display "\nFormato inválido. Use AAAA-MM-DD (ejemplo: 2024-03-15): " )
          ( pedir-fecha )
       )
  )
)

;Funciones para opción B
( define ( arrancar-opcion2 matriz )
   ( display "\nPor favor ingrese el ID de la persona que desea buscar: " )
   ( buscar-id matriz ( read ) 0 )
)
( define ( buscar-id matriz id count )
   ( if ( number? id )
        ( if ( = count ( vector-length matriz ) )
             ( begin
                ( display "\nEl número de identificación ingresado no ha sido encontrado, para volver al menú, presione ENTER...\n" )
                ( read-line )
                ( read-line )
                ( mostrar-menu matriz )
             )
             ( if ( and ( = id ( vector-ref ( vector-ref matriz count ) 0 ) )
                        ( string=? "True" ( vector-ref ( vector-ref matriz count ) 8 ) ) )
                  ( begin
                     ( display ( dibujar-tabla ( vector ( vector-ref matriz count ) ) ) )
                     ( display "\nBusqueda completada, presione ENTER para regresar al menú...\n" )
                     ( read-line )
                     ( read-line )
                     ( mostrar-menu matriz )
                  )
                  ( buscar-id matriz id ( + count 1 ) )
             )
        )
        ( begin
           ( display "Error, por favor ingrese un número de identificación correcto:" )
           ( buscar-id matriz ( read ) 0 )
        )
   )
)

;Funciones para opción C y D
( define ( arrancar-opcion3 matriz )
   ( display "\nPor favor ingrese el nombre del empleado, que desea buscar: " )
   ( buscar-n/a ( format "~a" ( read ) ) matriz #() 0 1 )
)
( define ( arrancar-opcion4 matriz )
   ( display "\nPor favor ingrese el primer apellido del empleado, que desea buscar: " )
   ( buscar-n/a ( format "~a" ( read ) ) matriz #() 0 2 )
)
( define ( buscar-n/a name matriz search count place )
   ( if ( = count ( vector-length matriz ) )
        ( if ( vector-empty? search )
             ( begin
                ( if ( = place 1 )
                     ( display "\nEl nombre ingresado no ha sido encontrado, para volver al menú, presione ENTER...\n" )
                     ( display "\nEl apellido ingresado no ha sido encontrado, para volver al menú, presione ENTER...\n" )
                )
                ( read-line )
                ( read-line )
                ( mostrar-menu matriz )
             )
             ( begin
                ( displayln ( dibujar-tabla search ) )
                ( display "\nBusqueda completada, presione ENTER para regresar al menú\n" )
                ( read-line )
                ( read-line )
                ( mostrar-menu matriz )
             )
        )
        ( if ( and ( string-ci=? name ( vector-ref ( vector-ref matriz count ) place ) )
                   ( string=? "True" ( vector-ref ( vector-ref matriz count ) 8 ) ) )
             ( buscar-n/a name matriz ( vector-append search ( vector ( vector-ref matriz count ) ) ) ( + count 1 ) place )
             ( buscar-n/a name matriz search ( + count 1 ) place )
        )
   )
)

;Funciones para opción E
( define ( arrancar-opcion5 matriz )
   ( display "\nPor favor ingrese los datos solicitados para su búsqueda:\n" )
   ( pedir-nombre matriz )
)
( define ( pedir-nombre matriz )
   ( display "\nIngrese el nombre del empleado que desea buscar: " )
   ( pedir-apellido matriz ( format "~a" ( read ) ) )
)
( define ( pedir-apellido matriz nombre )
   ( display "\nIngrese el primer apellido del empleado que deseas buscar: " )
   ( busqueda matriz nombre ( format "~a" ( read ) ) 0 #() )
)
( define ( busqueda matriz name lastname count search )
   ( if ( = count ( vector-length matriz ) )
        ( if ( vector-empty? search )
             ( begin
                ( display "\nEl nombre y el apellido ingresado, no fueron encontrados. Presione ENTER para regresar al menú...\n" )
                ( read-line )
                ( read-line )
                ( mostrar-menu matriz )
             )
             ( begin
                ( displayln ( dibujar-tabla search ) )
                ( display "Búsqueda completada. Presione ENTER para regresar al menú...\n" )
                ( read-line )
                ( read-line )
                ( mostrar-menu matriz )
             )
        )
        ( if ( and ( string-ci=? name ( vector-ref ( vector-ref matriz count ) 1 ) )
                   ( string-ci=? lastname ( vector-ref ( vector-ref matriz count ) 2 ) )
                   ( string=? "True" ( vector-ref ( vector-ref matriz count ) 8 ) ) )
             ( busqueda matriz name lastname ( + 1 count ) ( vector-append search ( vector ( vector-ref matriz count ) ) ) )
             ( busqueda matriz name lastname ( + count 1 ) search )
        )
   )
)

;Funciones para opción F
( define ( arrancar-opcion6 matriz )
   ( display "\nPor favor ingrese los datos solicitados para su busqueda:\n" )
   ( display "\nIngrese el número de identificación: " )
   ( cambio-salario matriz ( pedir-id ( read ) ) 0 )
)
( define ( cambio-salario matriz id count )
   ( if ( = count ( vector-length matriz ) )
        ( begin
           ( display "\nLa identificación no fue encontrada. Presione ENTER para regresar al menú...\n" )
           ( read-line )
           ( read-line )
           ( mostrar-menu matriz )
        )
        ( if ( and ( = id ( vector-ref ( vector-ref matriz count ) 0 ) )
                   ( string=? "True" ( vector-ref ( vector-ref matriz count ) 8 ) ) )
             ( begin
                ( printf "\nIngrese el nuevo salario para ~a ~a: "
                         ( vector-ref ( vector-ref matriz count ) 1 )
                         ( vector-ref ( vector-ref matriz count ) 2 ) )
                ( change-mt matriz count ( pedir-salario ( read ) ) )
             )
             ( cambio-salario matriz id ( + count 1 ) )
        )
   )
)
( define ( change-mt matriz fila newSalary )
   ( display "\nCambio completado. Presione ENTER para regresar al menú...\n" )
   ( read-line )
   ( read-line )
   ( mostrar-menu ( vector-append
                    ( vector-take matriz fila )
                    ( vector
                      ( vector-append
                        ( vector-take ( vector-ref matriz fila ) 6 )
                        ( vector newSalary )
                        ( vector-take ( vector-drop ( vector-ref matriz fila ) 7 ) 2 )
                        ( vector ( calcular-cc ( vector-append
                                                 ( vector-take ( vector-ref matriz fila ) 6 )
                                                 ( vector newSalary ) ) ) )
                      )
                    )
                    ( vector-drop matriz ( + fila 1 ) )
                  )
   )
)

;Funciones para opción G
( define ( arrancar-opcion7 matriz )
   ( display "\nPor favor ingrese el número de identificación, del empleado que se le va a dar de baja: " )
   ( change-state matriz ( pedir-id ( read ) ) 0 )
)
( define ( change-state matriz id count )
   ( if ( = count ( vector-length matriz ) )
        ( begin
           ( display "\nLa identificación no fue encontrada. Presione ENTER para regresar al menú...\n" )
           ( read-line )
           ( read-line )
           ( mostrar-menu matriz )
        )
        ( if ( and ( = id ( vector-ref ( vector-ref matriz count ) 0 ) )
                   ( string=? "True" ( vector-ref ( vector-ref matriz count ) 8 ) ) )
             ( begin
                ( display "\nCambio completado. Presione ENTER para regresar al menú...\n" )
                ( read-line )
                ( read-line )
                ( mostrar-menu ( vector-append
                                 ( vector-take matriz count )
                                 ( vector
                                   ( vector-append
                                     ( vector-take ( vector-ref matriz count ) 8 )
                                     ( vector "False" )
                                     ( vector-drop ( vector-ref matriz count ) 9 )
                                   )
                                 )
                                 ( vector-drop matriz ( + count 1 ) )
                               )
                )
             )
             ( change-state matriz id ( + count 1 ) )
        )
   )
)

;Funciones para opción H
( define ( arrancar-opcion8 matriz )
   ( print-activos matriz #() 0 )
)
( define ( print-activos matriz act count )
   ( if ( = count ( vector-length matriz ) )
        ( if ( vector-empty? act )
             ( begin
                ( display "\nNo hay empleados activos, para regresar al menú presione ENTER...\n" )
                ( read-line )
                ( read-line )
                ( mostrar-menu matriz )
             )
             ( begin
                ( displayln "\nLista de empleados activos: " )
                ( display ( dibujar-tabla act ) )
                ( display "\nBusqueda completada, para regresar al menú presione ENTER...\n" )
                ( read-line )
                ( read-line )
                ( mostrar-menu matriz )
             )
        )
        ( if ( string=? "True" ( vector-ref ( vector-ref matriz count ) 8 ) )
             ( print-activos matriz ( vector-append act ( vector ( vector-ref matriz count ) ) ) ( + count 1 ) )
             ( print-activos matriz act ( + count 1 ) )
        )
   )
)

;Funciones para opción I
( define ( arrancar-opcion9 matriz )
   ( print-inactivos matriz #() 0 )
)
( define ( print-inactivos matriz inact count )
   ( if ( = count ( vector-length matriz ) )
        ( if ( vector-empty? inact )
             ( begin
                ( display "\nNo hay empleados inactivos, para regresar al menú presione ENTER...\n" )
                ( read-line )
                ( read-line )
                ( mostrar-menu matriz )
             )
             ( begin
                ( displayln "\nLista de empleados inactivos: " )
                ( display ( dibujar-tabla inact ) )
                ( display "\nBusqueda completada, para regresar al menú presione ENTER...\n" )
                ( read-line )
                ( read-line )
                ( mostrar-menu matriz )
             )
        )
        ( if ( string=? "False" ( vector-ref ( vector-ref matriz count ) 8 ) )
             ( print-inactivos matriz ( vector-append inact ( vector ( vector-ref matriz count ) ) ) ( + count 1 ) )
             ( print-inactivos matriz inact ( + count 1 ) )
        )
   )
)

;Funciones para opción J
( define ( arrancar-opcion10 matriz )
   ( radar-cc matriz #() 0 )
)
( define ( radar-cc matriz alteration count )
   ( if ( = count ( vector-length matriz ) )
        ( if ( vector-empty? alteration )
             ( begin
                ( display "\nNo hay ningún error de integridad. Para regresar al menú presione ENTER...\n" )
                ( read-line )
                ( read-line )
                ( mostrar-menu matriz )
             )
             ( begin
                ( display "\nERROR DE INTEGRIDAD EN:\n" )
                ( print-mistakes alteration 0 )
                ( display "\nBusqueda completada, para regresar al menú, presione ENTER...\n" )
                ( read-line )
                ( read-line )
                ( mostrar-menu matriz )
             )
        )
        ( if ( = ( calcular-cc ( vector-ref matriz count ) ) ( vector-ref ( vector-ref matriz count ) 9 ) )
             ( radar-cc matriz alteration ( + count 1 ) )
             ( radar-cc matriz ( vector-append alteration ( vector ( vector-ref matriz count ) ) ) ( + count 1 ) )
        )
   )
)
( define ( print-mistakes alteration count )
   ( if ( = count ( vector-length alteration ) )
        ( void )
        ( begin
           ( printf "\nERROR DE INTEGRIDAD: Registro ID ~a (~a ~a) INVÁLIDO. CC Calculado: ~a | CC en DB: ~a"
                    ( vector-ref ( vector-ref alteration count ) 0 )
                    ( vector-ref ( vector-ref alteration count ) 1 )
                    ( vector-ref ( vector-ref alteration count ) 2 )
                    ( calcular-cc ( vector-ref alteration count ) )
                    ( vector-ref ( vector-ref alteration count ) 9 ) )
           ( print-mistakes alteration ( + count 1 ) )
        )
   )
)

;Arranque del programa
( mostrar-menu ( cargar-datos ) )