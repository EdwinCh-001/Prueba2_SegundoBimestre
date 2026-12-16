## REQUISITOS DE LA APP
Cada escenario esta escrito en Gherkin y es un criterio de aceptacion.

## Seleccion de rol 
 ### ESCENARIO 1: Entrar con un rol

 Dado que la aplicacion muestra la pantalla de inicio con los botones **"Entrar como conductor"** y **"Entrar como supervisor"**. 
 Cuando el usuario presiona uno de los botones entonces se abre la pantalla de ese rol.

 ### Escenario 2: Salir de rol
 Dado que el usuario esta en la pantalla de su rol cuando presiona un boton **"Salir"** entonces vuelve a la pantalla de inicio y la app deja de enviar posiciones.

## Deteccion de frenazos
 ### Escenario 1: Lectura del sensor
 Dado que el conductor tiene abierta su pantalla cuando el telefono se mueve por el desplazamiento del vehiculo entonces se ve la lectura del acelerómetro actualizándose y la indicacion de si es real o simulada.

 ### Escenario 2: Frenazo aislado
 Dado que el conducto tiene abierta su pantallacuando se detecta un freanaz, con el sensor real o con el boton **"Simular frenazo"**, y no hubo otro en el ultimo minuto. Entonces el frenazo se guarda con la posicion, pero no avisa al supervisor.

 ### Escenario 3: Conduccion brusca 
 Dado que ya se registro un frenazo cuando se detecta otro antes de que pase un minuto entonces el supervisor ve un aviso en su pantalla y en el chat aparece un mensaje del sistema con la alerta.

 ### Escenario 4: Freanzos separados 
 Dado que ya se registro un frenazo cuando el siguiente ocurre despues de mas de un minuto entonces no se avisa al supervisor.

## Posicion en el mapa
 ### Escenario 1: Seguimiento
 Dadodque el conductor concedio el permiso de ubicacion cuando pasan 15 segundos entonces su posicion se guarda y el marcador del vehiculo se mueve en el mapa del supervisor sin recargar la pantalla pues debe ser en tiempo real, junto al marcador fijo del punto de entrega.

 ### Escenario 2: Permiso denegado
 Dado que el conductor abre su pantalla cuando niegue el permiso de ubicacion entonces se muestra un mensaje que explica para que se necesita y la aplicacion no se cierra.

## Tiempo estimado de llegada 
 ### Escenario 1: Consulta de la ruta 
 Dado que existe una posicion del vehiculo cuando el supervisor abre su pantalla o presiona el boton **Actualizar** entonces se muestran la distancia y el tiempo que faltan para llegar al punto de entrega por carretera 
 
 ### Escensario 2: Falla de la API 
 Dado que la consulta de la api falla cuando el supervisor mira la tarjeta del tiempo de llegada entonces se muestra **No se pudo calcular el tiempo de llegada** con un boton **Reintentar** y la aplicacion no debe de cerrarse

## Chat
 ### Escenario 1: Mensaje en tiempo real
 Dado que los dos roles tiene el chat abierto en dispositivos distintos cuando uno envia un mensaje entonces otro lo ve aparecer sin recargar
 
 ### Escenario 2: Historial y mensajes del sistema 
 Dado que existen mensajes guardados cuando el usuario abre el chat entonces ve los mensajes anteriores en orden y los mensajes del sistema se distiguen de los escritos por las personas 