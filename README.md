# Porko

App de iOS para juntar plata entre amigos: un asado, un regalo, un viaje. Esta es la primera versión para abrir en Xcode y subir a TestFlight. Corre entera en el simulador, sin servidor y sin claves.

iOS 17 o posterior. Swift 5 (el compilador de Xcode 15 o más nuevo). iPhone, vertical.

## Abrir, correr y subir a TestFlight

No hace falta XcodeGen: `Porko.xcodeproj` ya está generado. Si te llegó `porko-ios.zip`, descomprimilo y seguí desde el paso 1.

1. Abrí `Porko.xcodeproj` con doble clic.
2. Si Xcode pregunta, confiá en el proyecto. Si ofrece actualizar la configuración, podés aceptar.
3. Arriba, el scheme tiene que ser **Porko**.
4. En el navegador, elegí el target **Porko** (el ícono de la app). Entrá a **Signing & Capabilities**.
5. Dejá marcado **Automatically manage signing**.
6. En **Team**, elegí tu equipo del Apple Developer Program. Si no aparece: Xcode → Settings → Accounts → agregá el Apple ID.
7. **Bundle Identifier** viene como `com.porko.app`. Es un placeholder. Si está tomado, cambialo (por ejemplo `com.tunombre.porko`) y usá **exactamente el mismo** al crear la app en App Store Connect.
8. Elegí un simulador de iPhone, o tu iPhone conectado, y apretá **Run** (⌘R).
9. Para el Archive: en el selector de destino elegí **Any iOS Device (arm64)**. Menú **Product → Archive**.
10. Cuando termina se abre el Organizer. **Distribute App → App Store Connect → Upload**.
11. En [App Store Connect](https://appstoreconnect.apple.com) creá la app con ese bundle id, si todavía no existe. En **TestFlight** esperá a que termine el procesamiento.
12. Los testers internos (gente de tu equipo en App Store Connect) pueden instalar sin revisión de Apple. Los externos necesitan la revisión beta.

La primera vez que subís un build, Connect pregunta por encriptación. El proyecto ya declara que no usa encriptación propia (`ITSAppUsesNonExemptEncryption` = false): solo HTTPS del sistema.

### Qué probar en el simulador

1. El splash y **Sumate a Porko**. El mail no se envía: **Ya confirmé** hace de link. También abre `porko://confirmar`.
2. **Tus Porkos**: Asado de fin de año, Regalo para Caro y Escapada a Cafayate.
3. **Armar un Porko**: motivo, aporte, amigos separados por coma, fecha. La meta es aporte × personas.
4. En el detalle, el anillo de progreso y quién pagó.
5. **Pagar mi parte**: confirma en el celu. No se cobra nada.
6. **Los más rápidos del Porko**, en el asado: Juan 4 min, Meli 12 min, Tomi 1 h, Fran todavía pensando.
7. **Recordatorios**: los tres textos, **Probar ahora (en segundos)** y **Recordarle por WhatsApp**.
8. En el asado, **Simular que Juan pagó**. Aparece el cartel «Juan pagó en 4 minutos. ¡Un rayo!» y, si aceptás el permiso, la push «💸 Juan ya puso en el Porko. Faltan 3.».

El permiso de avisos se pide en ese momento, no al abrir. En el simulador, WhatsApp no está instalado: se abre Safari con `wa.me`. En un iPhone con WhatsApp se abre la app. **Copiar mensaje** sirve en los dos.

Para volver a los datos de ejemplo: el menú **⋯ → Borrar datos de prueba**. **Salir** cierra la sesión y deja la cuenta guardada en el iPhone.

## Qué está implementado

- Splash con el isotipo (cinco burbujas y el chanchito) y el ícono de 1024.
- Registro e ingreso por mail, en el dispositivo.
- Inicio, crear un Porko, detalle con progreso, pagar tu parte.
- Ranking de quién pagó más rápido.
- Recordatorios que escalan, en local, y el mensaje de WhatsApp.
- `LSApplicationQueriesSchemes` con `whatsapp` y `whatsapp-api`.

Arquitectura MVVM. Los servicios son protocolos, con mock en memoria:

| Protocolo | Hoy | Falta |
| --- | --- | --- |
| `AuthService` | `MockAuthService` en UserDefaults | Backend, mail de verdad, sesión |
| `PorkoRepository` | `MockPorkoRepository` | API. El webhook de Mercado Pago es quien marca «pagó» |
| `PaymentService` | `MockPaymentService`, no cobra | `MercadoPagoPaymentService` + Checkout Pro |
| `NotificationService` | notificaciones locales | APNs. La key `.p8` va en el server, nunca en el repo |

Buscá `INTEGRACIÓN REAL` en `Porko/Services`. No hay tokens, secrets ni un access token de Mercado Pago.

Para apuntar el browser de Checkout Pro a un backend de prueba, sin marcar el pago como confirmado:

`UserDefaults` clave `porko.mp.backend` = `https://tu-api`

El factory sigue devolviendo el mock. Cuando el server exista, `PaymentServiceFactory.make` tiene que devolver `mercadoPago(repository:)`.

Las push remotas no se registran: sin el entitlement de Push, el Archive pediría un perfil que todavía no hace falta. `RemotePushTokenStore` es el gancho.

## Próximo

No está en esta versión:

- Onboarding en carrusel.
- Fuentes Bricolage Grotesque, Plus Jakarta Sans y Outfit. Hoy usa la redondeada del sistema. La wordmark del splash imita a Outfit.
- Celebración de «¡Porko completo!».
- Recap para Instagram Stories (`instagram-stories://`).
- Quién le debe a quién.

## Qué falta para publicar

Esto ya está en el proyecto: ícono 1024, bundle id placeholder, plist de WhatsApp, flag de encriptación, privacy manifest de UserDefaults (motivo `CA92.1`), pantallas navegables y avisos locales.

### TestFlight interno

Con la cuenta de desarrollador y un Mac, el Archive del paso 9 es el único trabajo que falta para un build de prueba interno. No hacen falta screenshots ni una URL de privacidad para testers del equipo.

Sigue bloqueando ese upload:

- Apple Developer Program y un Team de firma.
- Un bundle id libre, el mismo en Xcode y en App Store Connect.
- Crear la ficha de la app en App Store Connect.
- Correr el Archive en un Mac. Este repo no se compiló con Xcode (ver abajo).

### TestFlight externo y App Store

Además de lo anterior:

- URL de política de privacidad, mail de contacto y notas para el revisor (TestFlight externo).
- Screenshots, descripción, clasificación por edad y privacy nutrition labels (App Store).
- Backend real. El pago de esta versión es simulado: no lo presentes como un cobro de Mercado Pago en la ficha pública.
- Credenciales de Mercado Pago solo en el server (marketplace, Checkout Pro, webhook firmado).
- Key de APNs (`.p8`) en el server y la capability Push en el target, el día que los avisos salgan del dispositivo.
- Dominio y universal links si el mail de confirmación deja de ser `porko://confirmar`.

## Cómo está armado el proyecto

```
Porko.xcodeproj          se abre directo
project.yml              spec de XcodeGen, por si regenerás
Porko/App                entrada y estado
Porko/Domain             plata, copy, ranking
Porko/Models
Porko/Services           protocolos y mocks
Porko/ViewModels
Porko/Views
Porko/Assets.xcassets    AppIcon 1024, accent, color de launch
.github/workflows/ios.yml
```

El workflow compila para el simulador, sin firma, en `macos-15`:

```bash
xcodebuild -project Porko.xcodeproj -scheme Porko \
  -destination 'generic/platform=iOS Simulator' \
  CODE_SIGNING_ALLOWED=NO build
```

No archiva en CI: el Archive necesita tu certificado.

Si tenés XcodeGen y querés regenerar: `brew install xcodegen && xcodegen generate`. El proyecto que hay que abrir es el `xcodeproj` del repo. `scripts/generate_xcodeproj.py` es el generador que se usó para crearlo sin una Mac.

### Chequeos que sí corrieron acá

No hay Xcode ni un runner de macOS en este entorno, así que **la app de SwiftUI no se compiló contra el SDK de iOS**. Con Swift 6.0.3 en modo Swift 5 se typechequeó el modelo, los view models y `AppModel`, y se ejecutó la lógica sin UIKit. Los archivos que importan SwiftUI, UIKit, UserNotifications o AuthenticationServices solo se parsearon:

```bash
swiftc -swift-version 5 -o /tmp/check_domain \
  scripts/check_domain.swift \
  Porko/Domain/*.swift \
  Porko/Models/Models.swift \
  Porko/Services/Protocols.swift \
  Porko/Services/MockAuthService.swift \
  Porko/Services/MockPorkoRepository.swift
/tmp/check_domain
python3 scripts/check_copy.py
```

Eso fija la copy (registro, ranking, «el chanchito tiene hambre», el mensaje de WhatsApp) y el formato `$12.500`.

Los SVG del isotipo no estaban en el workspace. El ícono y el splash están redibujados con la paleta: verde `#12C98A`, teal `#0B6E69`, amarillo `#FFC736`, coral `#FF6F59`, noche `#0F2524`, crema `#FFF9EE`.
