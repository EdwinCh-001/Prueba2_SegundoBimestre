# RutaSegura: guía de diseño UI (v3)

Reemplaza a las versiones anteriores.

## 0. Reglas

1. El documento **REQUISITOS DE LA APP** (Gherkin) es el contrato. Esta guía solo define cómo se ve y manda el contrato en caso de duda.
2. No agregar funciones, datos ni botones que no estén en un escenario. Si el código ya tiene alguno, no borrar lógica sin consultarlo.
3. Los mockups definen el estilo. Lo que muestran y el contrato no pide, **no se implementa**: foto, versión, servidor, estado "En línea", precisión GPS, "Último frenazo", mapa del conductor, línea de ruta, velocidad, barra de progreso, "hace 15s", contador de mensajes, adjuntar, micrófono, doble check.
4. Única adición de navegación: botón para abrir el chat en cada rol y flecha para volver.

## 1. Estilo

| Token | Hex | Uso |
|---|---|---|
| `sage` | `#537A6D` | Botón conductor, enviar |
| `deep` | `#264645` | Botón supervisor, mensaje propio |
| `background` | `#F8F8F4` | Fondo |
| `surface` | `#FFFFFF` | Tarjetas |
| `soft` | `#E5E7DB` | Chips, mensaje recibido |
| `border` | `#DCDFD6` | Bordes |
| `ink` | `#141A19` | Texto |
| `textSecondary` | `#66706C` | Texto secundario |
| `danger` | `#B4363C` | Salir |
| `alertBg` | `#F8E1D6` | Alerta |
| `alertAccent` | `#9E4329` | Borde y texto de alerta |
| `systemBg` | `#FBF3E1` | Mensaje del sistema |
| `systemBorder` | `#D99A3D` | Borde del sistema |
| `mapDark` | `#344655` | Mapa del supervisor |
| `vehicle` | `#3F86E0` | Marcador del vehículo |

- Fuente Inter o la del sistema.
- Márgenes 16, separación 12, radios 14 (tarjetas) y 10 (botones).
- Botones de al menos 48 de alto. Iconos lineales.

## 2. Inicio

- Logo de ruta en S, "RutaSegura" y "Sistema de Monitoreo".
- Ilustración isométrica (`assets/images/hero_isometrico.png`).
- Tarjeta "Selección de rol" con dos botones grandes, icono y flecha:
  - **"Entrar como conductor"** (`sage`, volante).
  - **"Entrar como supervisor"** (`deep`, velocímetro).
- Cada botón abre la pantalla de su rol.

## 3. Conductor

- **Cabecera:** "Conductor" y botón **"Salir"**.
- **Permiso denegado:** tarjeta `systemBg` bajo la cabecera con icono de ubicación y el texto: "Necesitamos tu ubicación para mostrar el vehículo al supervisor y calcular la llegada." La app sigue abierta y usable.
- **Acelerómetro:** tarjeta con medidor semicircular, lectura grande en m/s² que se actualiza y un chip con icono y texto: **"Sensor real"** o **"Lectura simulada"**.
- **Botón "Simular frenazo":** contorno, ancho completo.
- **Botón "Chat":** fijo abajo.
- No mostrar al conductor el aviso de conducción brusca en esta pantalla.

## 4. Supervisor

- **Cabecera:** "Panel supervisor" y botón **"Salir"**.
- **Aviso:** tarjeta `alertBg` con triángulo y "Conducción brusca detectada". Solo tras dos frenazos con menos de un minuto entre ellos. Un frenazo aislado no muestra nada.
- **Tarjeta de llegada**, dos estados:
  - Correcto: distancia y tiempo en cifras grandes, "Por carretera" y botón **"Actualizar"**.
  - Error: **"No se pudo calcular el tiempo de llegada"** y botón **"Reintentar"**. No mostrar cifras antiguas como actuales.
- **Mapa oscuro:** ocupa el resto. Marcador del vehículo que se mueve sin recargar y marcador fijo del punto de entrega con etiqueta. Mantener la atribución del mapa.
- **Barra "Chat con conductor":** flotante abajo.

## 5. Chat

- Cabecera con volver y "Chat".
- Historial en orden cronológico, con hora.
- Recibido: izquierda, `soft`. Propio: derecha, `deep` con texto blanco. Cada uno con el nombre del rol.
- **Sistema:** centrado, `systemBg`, borde `systemBorder`, icono de advertencia y etiqueta "Sistema". Debe distinguirse sin depender solo del color.
- Entrada: "Escribir mensaje..." y botón de enviar.
- Los mensajes nuevos aparecen sin recargar.

## 6. Acabado

- Presionar un botón: escala 0.97.
- El aviso y los mensajes nuevos entran con una animación corta.
- Respetar la opción de reducir movimiento.
- Sin desbordes a 360 de ancho ni con el teclado abierto.

## 7. Verificación contra el contrato

| Escenario | Comprobación visual |
|---|---|
| Rol: entrar | Cada botón abre su pantalla |
| Rol: salir | Vuelve al inicio y dejan de enviarse posiciones |
| Sensor: lectura | El valor cambia e indica real o simulado |
| Frenazo aislado | Se guarda con posición, sin aviso |
| Conducción brusca | Aviso al supervisor y mensaje del sistema en el chat |
| Frenazos separados | Más de un minuto: sin aviso |
| Seguimiento | Cada 15 s se guarda y mueve el vehículo en tiempo real; entrega fija |
| Permiso denegado | Mensaje explicativo, sin cierre |
| Consulta de ruta | Distancia y tiempo al abrir o al tocar Actualizar |
| Falla de API | Mensaje de error, Reintentar, sin cierre |
| Chat en tiempo real | El otro dispositivo lo ve sin recargar |
| Historial | Mensajes en orden; los del sistema se distinguen |