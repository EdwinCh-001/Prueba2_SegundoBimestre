# RutaSegura

Aplicacion Flutter para el seguimiento de traslados entre conductor y supervisor.

## Configuracion de Supabase

Ejecute el archivo de migracion [202612161930_create_rutasegura_tables.sql](supabase/migrations/202612161930_create_rutasegura_tables.sql) desde el editor SQL de Supabase. Crea las tablas:

- `positions`
- `braking_events`
- `messages`

La aplicacion ya tiene configurada la URL y la clave publicada del proyecto Supabase.

## Ejecucion

```powershell
flutter pub get
flutter run
```

## APK release

```powershell
flutter build apk --release
```

El APK generado queda en `build/app/outputs/flutter-apk/app-release.apk`.
La clave de CARTO se configura en `lib/core/config/map_config.dart`. Las claves de mapas se incluyen en la app cliente, así que configura restricciones y límites de uso desde CARTO antes de publicar. La atribución CARTO/OpenStreetMap debe permanecer visible.
