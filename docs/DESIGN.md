# RutaSegura: guía de diseño UI

## 0. Reglas para quien implemente

- Este archivo define **solo apariencia**: estructura, estilo y microinteracciones visuales.
- **No modificar** lógica, sensores, GPS, mapas, base de datos, chat, navegación ni estados. Eso lo define el documento de funcionalidad, que manda en caso de conflicto.
- Los textos y cifras de ejemplo (2.1 m/s², 6.4 km, Juan Pérez) son marcadores. Se muestran los datos reales de la app.
- No dibujar el marco del teléfono ni la barra de estado. Respetar las áreas seguras.
- Objetivo: replicar las 4 imágenes de referencia, con acabado moderno.

## 1. Sistema de diseño

### 1.1 Colores

| Token | Hex | Uso |
|---|---|---|
| `primary` | `#2F76B5` | Botón Conductor, iconos, enviar |
| `primaryBright` | `#2B7BE0` | Burbuja propia, "Volver" |
| `navy` | `#1F4E74` | Cabecera del Supervisor |
| `teal` | `#2B5566` | Botón Supervisor |
| `ink` | `#111C2E` | Títulos |
| `textSecondary` | `#5B6472` | Subtítulos y metadatos |
| `background` | `#F3F5F8` | Fondo de pantalla |
| `surface` | `#FFFFFF` | Tarjetas y barras |
| `border` | `#D5DAE1` | Bordes y divisores |
| `success` | `#1E8E4A` | Estados activos |
| `successSoft` | `#DFF3E6` | Fondo de chips activos |
| `danger` | `#D9342B` | Salir, badge, frenazo |
| `alertBg` | `#FDEEC2` | Fondo de alerta |
| `alertBorder` | `#C8432F` | Borde de alerta |
| `alertText` | `#8E1B12` | Texto de alerta |
| `warning` | `#B7862B` | Icono de mensaje de sistema |
| `bubbleIn` | `#DBE9E8` | Burbuja recibida |
| `systemBg` | `#F0F0F0` | Mensaje de sistema |

### 1.2 Tipografía

Fuente **Inter** (alternativa: la del sistema). Cifras tabulares en datos que cambian.

| Estilo | Tamaño / peso | Uso |
|---|---|---|
| `display` | 28 / 700 | Valor de desaceleración |
| `titleApp` | 24 / 700 | "RutaSegura" |
| `titleSection` | 20 / 700 | "Selección de rol", título del chat |
| `titleCard` | 17 / 600 | Títulos de tarjeta |
| `body` | 15 / 400 | Texto general y mensajes |
| `button` | 16 / 600 | Botones |
| `caption` | 13 / 400 | Horas, ayudas, metadatos |

### 1.3 Medidas

- Espaciado: 4, 8, 12, 16, 24, 32.
- Margen lateral de pantalla: 16. Padding de tarjeta: 16. Separación entre tarjetas: 12.
- Radios: chips 8, botones 12, tarjetas 16, burbujas 18.
- Sombra de tarjeta: `0 4 16 rgba(17,28,46,0.08)`.
- Área táctil mínima: 48 × 48.
- Iconos: estilo lineal redondeado (Lucide o Material Symbols Rounded), 22–24.

## 2. Pantalla 1: Selección de rol

```
┌───────────────────────────────┐
│ [camión] RutaSegura           │
│          Sistema de Monitoreo │
├───────────────────────────────┤
│        [ ILUSTRACIÓN ]        │
│ ┌───────────────────────────┐ │
│ │     Selección de rol      │ │
│ │ [◎ Entrar como Conductor] │ │
│ │ [▤ Entrar como Supervisor]│ │
│ │   Texto de ayuda          │ │
│ └───────────────────────────┘ │
│ ───────────────────────────── │
│ Conexión: Activo | Versión    │
└───────────────────────────────┘
```

- **Cabecera:** fondo blanco, divisor inferior 1 px. Camión con líneas de velocidad (48) en `primary`; a la derecha título `titleApp` y subtítulo `body` en `textSecondary`.
- **Fondo:** degradado vertical suave de `#F7FAFC` a `#EEF3F8`.
- **Ilustración:** centrada, 85 % del ancho, estilo plano en azules y café claro (camión, cajas, bodega, mapa en un móvil, pin con reloj, globo de chat, ruta punteada). Recurso: `assets/images/hero_logistica.png`.
- **Tarjeta de rol:** blanca, radio 16, padding 24, título centrado.
- **Botones:** ancho completo, alto 56, icono + texto centrados en blanco. Conductor en `primary` con icono de volante. Supervisor en `teal` con icono de gráfica con check. Separación 16.
- **Ayuda:** `caption`, centrada, máximo 2 líneas: "Selecciona tu rol para iniciar el seguimiento y comunicación".
- **Pie:** divisor y texto `caption` centrado. La palabra de estado va en `success`.

## 3. Pantalla 2: Conductor

```
┌───────────────────────────────┐
│ RutaSegura           [⇥ Salir]│
│ Conductor: Ruta #04           │
├───────────────────────────────┤
│ ⏱ Acelerómetro & Conducción   │
│  [medidor]  Desaceleración    │
│             2.1 m/s²          │
│             [✓ Sensor Real]   │
│  [ Simular Frenazo ]          │
├───────────────────────────────┤
│ ⏱ Último Frenazo              │
├───────────────────────────────┤
│  [ MAPA + chip GPS ]          │
├───────────────────────────────┤
│ ⏱ Telemetría en tiempo real   │
├───────────────┬───────────────┤
│ 💬 Chat (2)   │ 📍 Entrega    │
└───────────────┴───────────────┘
```

La cabecera y la barra inferior son fijas. El centro se desplaza.

- **Cabecera:** blanca, divisor inferior. Botón "Salir" sólido `danger`, texto blanco, icono de salida, radio 8.
- **Tarjeta acelerómetro:**
  - Título con icono de velocímetro.
  - Fila: medidor semicircular (40 % del ancho), pista gris gruesa, arco de valor en `success`, aguja y eje en `#24425C`. A la derecha etiqueta `body`, valor `display` y chip.
  - Chip: `successSoft`, texto `success`, icono check.
  - "Simular Frenazo (+7.8 m/s²)": botón con contorno `border`, fondo blanco, alto 48, ancho completo, icono de pulso.
- **Tarjeta último frenazo:** icono cronómetro `danger`; etiqueta `titleCard`, estado en negrita y dos líneas `caption`.
- **Mapa:** tarjeta sin padding, alto aproximado 280, radio 16 con recorte. Marcador circular `primary` con icono de auto, borde blanco y halo translúcido. Chip GPS arriba a la izquierda sobre `successSoft`, con icono de barras de señal.
- **Tarjeta telemetría:** icono cronómetro `success`, título y "Último envío: hace 4s".
- **Barra inferior:** blanca, sombra superior, dos mitades separadas por un divisor vertical.
  - Izquierda: icono de chat `primary`, "Chat" en negrita, badge circular `danger` y "1 sin leer" en `caption`.
  - Derecha: pin `primary`, "Punto de Entrega:" y nombre en negrita.

## 4. Pantalla 3: Supervisor

```
┌───────────────────────────────┐
│ RutaSegura (navy)     [Salir] │
├───────────────────────────────┤
│ ⚠ ALERTA: CONDUCCIÓN BRUSCA   │
├───────────────────────────────┤
│ ETA             [⟳ Actualizar]│
├───────────────────────────────┤
│                               │
│        MAPA CON RUTA          │
│  ┌─────────────────────────┐  │
│  │ 💬 Chat con Conductor  › │  │
└──┴─────────────────────────┴──┘
```

- **Cabecera:** fondo `navy` que se extiende bajo la barra de estado, textos blancos. Subtítulo "Panel de Supervisor - Monitoreo En Vivo". "Salir" en botón claro `#DCE6EF` con texto `ink`.
- **Alerta:** fondo `alertBg`, borde 1.5 `alertBorder`, radio 12. Triángulo rojo y título en mayúsculas 16 / 700 en `alertText`; detalle `body` separado por puntos medios. Solo se muestra cuando la funcionalidad indique alerta.
- **Tarjeta ETA:** título `titleCard`. Icono de carretera con auto a la izquierda; "Distancia" y "Tiempo por carretera" con valores en negrita; estado del tránsito debajo. A la derecha, botón "Actualizar" con contorno e icono de recarga, y "Actualizado hace 15s" en `caption`.
- **Mapa:** ocupa todo el alto restante, a lo ancho de las tarjetas.
  - Ruta: línea `#2F6FE4` de 6 px con borde más oscuro, esquinas redondeadas.
  - Vehículo: auto visto desde arriba, rotado según el rumbo si ese dato ya existe.
  - Destino: pin `navy` con bandera a cuadros y etiqueta blanca "Punto de Entrega / nombre".
- **Barra de chat:** tarjeta flotante sobre el borde inferior del mapa: icono de chat `navy`, título con contador, "Última posición" en `caption` y chevron a la derecha.

## 5. Pantalla 4: Chat

```
┌───────────────────────────────┐
│ ‹ Volver | Chat - Ruta #04    │
│ Conductor • Supervisor • línea│
├───────────────────────────────┤
│      [ ⚙ SISTEMA: alerta ]    │
│ [recibido]                    │
│                    [ propio ] │
│      [ ⚙ SISTEMA: ETA ]       │
├───────────────────────────────┤
│ 🎤 [ Escribir mensaje... ] (➤)│
└───────────────────────────────┘
```

- **Cabecera:** blanca. "Volver" en `primaryBright` con chevron, divisor vertical corto y título `titleSection`. Debajo, participantes en `caption` centrado y "En línea" en `success`.
- **Fondo:** blanco.
- **Mensaje de sistema:** centrado, 85 % del ancho, `systemBg`, borde `border`, radio 14, icono de chip `warning` arriba, texto centrado y hora.
- **Recibido:** a la izquierda, `bubbleIn`, texto `ink`, esquina inferior izquierda con radio 4.
- **Propio:** a la derecha, `primaryBright`, texto blanco, esquina inferior derecha con radio 4.
- **Burbujas:** ancho máximo 80 %, padding 14 × 12, hora `caption` abajo a la derecha, separación 16.
- **Alineación:** izquierda y derecha dependen del usuario actual, así que cada rol ve lo suyo a la derecha.
- **Barra de entrada:** fija, divisor superior. Micrófono lineal (decorativo si la funcionalidad no define voz), campo con borde de radio 12 y alto 48, botón circular de 48 `primaryBright` con avión de papel blanco.

## 6. Toques modernos (solo visuales)

- Botones: escala 0.97 al presionar, 120 ms, y respuesta háptica ligera.
- Alerta: entrada deslizando desde arriba (250 ms) y un único pulso en el icono.
- Medidor: la aguja se anima entre valores (300 ms). El arco pasa de verde a ámbar y rojo según la intensidad, usando los umbrales ya definidos en la funcionalidad.
- Mensajes nuevos: aparición con fundido y desplazamiento de 8 px.
- Respetar la opción de reducir movimiento.

## 7. Lista de verificación

- [ ] Las 4 pantallas coinciden en orden, proporciones y colores.
- [ ] Sin desbordes en pantallas de 360 de ancho ni con el teclado abierto.
- [ ] El estado nunca se comunica solo con color (hay icono o texto).
- [ ] Ningún cambio en la lógica existente.