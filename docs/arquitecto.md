## contexto de la aplicacion
Una empresa de logistica trsalada autos nuevos dasde el patio de un concesionario hasta el punto de entrega, si un auto sufre un choque o el conductor comete una infraccion duante el traslado, la empresa paga el daño o la multa. Por eso quiere una aplicacion para 2 personas: el conductor que hace el traslado y el supervisor de operaciones. 
EL telefono del conductor, en el soporte del auto, comparte su posicion y detecta los frenazos bruscos. El supervisor ve el vehiculo en un mapa, sabe cuanto le falta para llegar y conversa con el conductor por chat. Un frenazo aislado, como el de un semaforo, solo se registra; dos frenazos en un minuto son señal de conduccion peligrosa y se avvisan al supervisor.
El punto de entrega esta en latitud -0.2105 y la longitud -78.4910

### Stack tecnologico
- Flutter 
- supabase como base de datos y para el chat en tiempo real, no se debe de usar supabase Auth pues los roles deben de estar definidos en la aplicacion. No es necesario una gestion completa de usuarios, se debe de trabajar con datos quemados.
- Un mapa sin costo de uso, usaremos CARTO Basemaps
- Una api de rutas que entregue la distancia y el tiempo por carretera. Aun esta por decidirse entre la mejor que cumpla caracteristicas de gratuidad y varias peticiones las elegidas son OSRM, GraphHopper o openrouteservice.
- Arquitectura Clean + Features sliced

### QUE DEBE DE SENSAR LA APP
Debe de usar el acelerometro del telefono del conductor para reconocer un frenazo brusco: una desaceleracionfuerte que dura una fraccion de segundo. Con el telefono quieto sobre la mesa la lectura ronda 0.

### Simulador 
La app debe de incluir un simulador del sensor para validar pruebas inmediatas, debe de ser un interruptor visible para pasar del **sensor real** al **modo simulado**. Ademas, tambien debe de incluir un boton **Simular frenazo** que produzca el evento completo. En pantalla siempre debe de ser visible si la lectura es **real** o **simulada**. La pantalla nunca debe de cambiar segun la fuente: el cambio entre sensor real y simulador se hace fuera de ella.

### BASE DE DATOS 
La base de datos necesita guradar mensajes del chat, las posiciones enviadas y lo eventos detectados. 

### Entregables 
- APK en modo release
- Repositorio de Github
- VERIFICACION.md con el formato indicado  

