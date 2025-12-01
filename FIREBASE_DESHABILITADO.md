# Firebase Temporalmente Deshabilitado

## ¿Qué hice?

Comenté todo el código relacionado con Firebase y notificaciones para que la app funcione sin necesidad de configurar Firebase ahora mismo.

## Archivos Modificados

### 1. `lib/main.dart`
- ✅ Comenté la importación de `firebase_core`
- ✅ Comenté la inicialización de Firebase
- ✅ Comenté la inicialización de NotificationService
- ✅ Agregué comentarios TODO para cuando implementes la Tarea 10

### 2. `lib/core/services/notification_service.dart`
- ✅ Comenté la importación de `firebase_messaging`
- ✅ Comenté todo el código que usa Firebase
- ✅ Dejé un método `initialize()` vacío que no hace nada
- ✅ Agregué comentarios explicando que se implementará en la Tarea 10

## ¿Por qué?

Firebase solo se necesita para las **notificaciones push** (Tarea 10 del plan de implementación). Como esa tarea aún no está implementada, no necesitas Firebase configurado para probar el resto de la app.

## ¿Qué funciona ahora?

✅ **TODO funciona excepto notificaciones:**
- Autenticación (Supabase)
- Home y menú del día
- Catálogo de platos
- Reservas
- Pedidos y carrito
- Historial
- Panel de cocina
- Gestión de admin
- Reportes
- **Nuevo:** UI/UX mejorado y accesibilidad

## ¿Cuándo descomentar?

Cuando llegues a la **Tarea 10: Implement Notifications Module**, necesitarás:

1. **Configurar Firebase:**
   - Crear proyecto en Firebase Console
   - Descargar `google-services.json` (Android)
   - Descargar `GoogleService-Info.plist` (iOS)
   - Colocarlos en las carpetas correctas

2. **Descomentar el código:**
   - En `lib/main.dart`: Descomentar las líneas marcadas con TODO
   - En `lib/core/services/notification_service.dart`: Descomentar todo el código

3. **Probar notificaciones:**
   - Notificaciones de recordatorio de reserva
   - Notificaciones de pedido listo
   - Notificaciones de nuevas promociones

## Ejecutar la App

Ahora puedes ejecutar sin errores:

```bash
flutter run
```

La app cargará correctamente y verás:
- ✅ Supabase inicializado
- ✅ Servicios de storage y conectividad funcionando
- ✅ Nuevo tema y diseño aplicado
- ✅ Sin errores de Firebase

## Notas

- Firebase está **completamente deshabilitado** por ahora
- No afecta ninguna funcionalidad actual
- Cuando implementes la Tarea 10, solo descomenta el código
- Los comentarios TODO te guiarán sobre qué descomentar
