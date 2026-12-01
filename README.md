# Gesto Pago

Aplicación de pagos de servicios y recargas para Android y web, desarrollada con Flutter y Dart. Ambas interfaces usan la misma API, las mismas credenciales y una sola sesión activa por usuario.

## Funciones

- Registro por pasos: datos personales, identificación, contacto, domicilio, actividad económica, seguridad y revisión. Permite volver y corregir los datos antes de enviarlos. La confirmación muestra la cuenta y el saldo inicial devueltos por la API.
- Inicio de sesión con correo, contraseña y Google Authenticator. La vinculación se realiza mediante QR o clave manual. El código se verifica al completar los seis dígitos, con un botón disponible y control de solicitudes duplicadas.
- Catálogo de recargas y servicios, con búsqueda, filtros, páginas de 10 elementos, precios, leyendas e imágenes asociadas al servicio. Cuando una imagen no está disponible se muestran sus iniciales.
- Detalle del producto, selección de importe, referencia y cuenta de cargo. Revisión de la compra y autorización mediante PIN, con progreso durante el envío.
- Resultado de pago exitoso, pendiente o fallido. Los pendientes permiten consultar su estado; los fallidos muestran el motivo y el mensaje de GestoPago.
- Historial de 10 operaciones por página, con importe, fecha, estado y detalle por UPC. La cuenta se muestra con sus últimos cuatro dígitos.
- Consulta de cuentas propias, saldo y estado. La interfaz es de consulta, sin acciones de cancelación.
- Cierre de sesión, renovación del acceso y confirmación para continuar en otro dispositivo cerrando la sesión anterior.

La web utiliza una distribución de escritorio y el móvil, navegación inferior. Comparten colores, componentes y validaciones, con ajustes para pantallas pequeñas, texto ampliado y estados de carga, error y listas vacías.

## Estructura

El código se organiza por módulos en `lib/features`: `auth`, `registration`, `catalog`, `purchases`, `history` y `accounts`. Cada módulo separa datos, modelos y presentación según su función. Los repositorios consumen la API; los controladores y modelos de vista administran los formularios y estados de pantalla.

`lib/core` reúne la conexión HTTP, configuración y componentes compartidos. `lib/app` contiene el tema, la navegación y la distribución de web y móvil. Las reglas de autorización, los saldos, la confirmación de pagos y las sesiones se resuelven en el backend.

## Configuración y ejecución

Se necesita Flutter compatible con Dart `^3.13.4`, Chrome para la web y Android SDK para compilar la APK. Para usar un teléfono físico, activa la depuración USB y comprueba que pueda acceder a la API.

```powershell
flutter pub get
flutter devices
```

La dirección de la API se configura con `API_BASE_URL`. Puede guardarse en un `.env` local en la raíz:

```env
API_BASE_URL=https://tu-api.com
```

El archivo se entrega a Flutter con `--dart-define-from-file`; no se carga como un recurso público. Incluye únicamente configuración pública del cliente, nunca contraseñas del servidor ni claves de integración. Al cambiar la dirección es necesario volver a ejecutar o compilar la aplicación.

Para ejecutar la web con la API local:

```powershell
flutter run -d chrome --web-port=5173 --dart-define=API_BASE_URL=http://localhost:8080
```

Para ejecutar en un dispositivo Android, sustituye `ID_DISPOSITIVO` por el identificador mostrado en `flutter devices`:

```powershell
flutter run -d ID_DISPOSITIVO --dart-define-from-file=.env
```

En un teléfono físico, `localhost` corresponde al teléfono; la dirección debe ser la URL del servidor o la IP de la computadora accesible desde la misma red. En desarrollo Android, si no se indica una dirección, se utiliza `http://10.0.2.2:8080`. Las compilaciones de producción requieren HTTPS.

### Compilación

```powershell
flutter build web --release --dart-define-from-file=.env
flutter build apk --release --dart-define-from-file=.env
```

La web se genera en `build/web` y la APK en `build/app/outputs/flutter-apk/app-release.apk`. Si el hosting dirige `/api` al backend bajo el mismo dominio de la web, la compilación web puede usar `--dart-define=API_BASE_URL=/api`.

La firma Android de entrega utiliza `android/key.properties` con `storeFile`, `storePassword`, `keyAlias` y `keyPassword`. Este archivo y el almacén de firma están excluidos de Git y deben conservarse de forma privada.

## Integración con la API

Las solicitudes con cuerpo usan JSON. El acceso protegido se envía en `Authorization: Bearer <token>`. La API compartida está en [gesto_pago_api](https://github.com/IsaacCanoH/gesto_pago_api).

| Método | Endpoint | Datos utilizados |
| --- | --- | --- |
| POST | `/clientes` | Datos personales, contacto, domicilio, empleo, contraseña y verificación del correo; devuelve `clienteId`, `numeroCuenta` y `saldoInicial`. |
| GET | `/catalogos/nacionalidades`, `/catalogos/ocupaciones` | Listas para seleccionar valores del registro. |
| GET | `/catalogos/codigos-postales/{codigoPostal}` | Domicilio de México: estado, municipio y colonias, con ciudad cuando está disponible. |
| POST | `/auth/totp/login` | `correo` y `contrasena`; devuelve el reto y los datos de vinculación cuando corresponda. |
| POST | `/auth/2fa/verificar` | `idVerificacion`, `codigo` y `plataforma`; devuelve el acceso o un conflicto de sesión. |
| POST | `/auth/sesion/reemplazar`, `/auth/sesion/cancelar-reemplazo` | `confirmacion` recibida al detectar una sesión activa. |
| GET | `/auth/sesion`, `/auth/csrf` | Comprobación de sesión y preparación del token CSRF de la web. |
| POST | `/auth/refresh`, `/auth/logout` | Renovación del acceso y cierre de sesión. |
| POST | `/clientes/buscar` | Correo y paginación para consultar el nombre del cliente autenticado. |
| GET | `/gestopago/productos` | Productos, servicios, identificadores, tipo, precio y leyenda; se agrupan y paginan en la interfaz. |
| GET | `/cuentas/propias`, `/cuentas/propias/gestion` | Cuentas para pagar y listado de saldo, estado y terminación. |
| POST | `/pagos` | Cuenta, servicio, producto, tipo, importe, referencia y PIN. |
| POST | `/pagos/consultar` | `upc` y `ocultarNumeroCuenta: true`; devuelve el detalle y estado del pago. |
| POST | `/pagos/historial` | `pagina` y `tamanio: 10`; devuelve operaciones y datos de paginación. |

Ejemplo de una solicitud de pago; los identificadores e importes se obtienen del catálogo y de las cuentas del usuario:

```json
{
  "idCuenta": 7,
  "idServicio": 1,
  "idProducto": 123,
  "tipoFront": 1,
  "montoPago": 100.00,
  "referencia": "5512345678",
  "pin": "483927"
}
```

La mayoría de las respuestas utiliza `codigo`, `mensaje` y `datos`. Los errores de validación incluyen `errores` por campo; el historial contiene `datos.content` y `datos.page`. El envío y la consulta individual de pagos devuelven directamente la operación, con `upc`, `monto`, `estatus` y sus datos de detalle. Un pago se presenta como exitoso únicamente cuando su estado es `EXITOSO`.

Las imágenes se cargan desde la ruta de servicios de GestoPago usando `idServicio`. Los catálogos de registro se consultan en las tablas de la API y se guardan temporalmente en memoria para evitar cargas repetidas. El catálogo muestra todos los países. México utiliza la consulta postal; los demás permiten captura manual. El correo confirmado muestra borde verde, palomita y el texto «Correo validado». Las cuentas nuevas reciben $100 MXN de saldo inicial.

## Validaciones y seguridad

El registro valida mayoría de edad, formatos de CURP y RFC, correo Gmail, teléfonos de 10 dígitos, código postal de 5 e ingreso positivo. Al seleccionar México, el domicilio se completa con su código postal: estado y municipio son de solo lectura, y la colonia se elige de las opciones disponibles. En otros países esos campos se capturan manualmente con letras, números y espacios; el código postal admite hasta 20 caracteres. Al cambiar de país se limpian los datos de ubicación y se descartan consultas pendientes. Nacionalidad y ocupación conservan sus listas con búsqueda. Correo, CURP y RFC se consultan en la API al salir del campo si el formato es válido. La comprobación muestra un indicador, evita consultas repetidas y descarta respuestas de valores anteriores; antes de avanzar se exige una verificación correcta. El correo también se confirma con un código enviado por Brevo: vence en cinco minutos y puede reenviarse después de un minuto. Los errores aparecen junto al campo y el exceso de longitud se bloquea sin agregar mensajes de límite.

La contraseña tiene exactamente 8 caracteres e incluye mayúscula, minúscula, número y símbolo. El formulario muestra sus requisitos y progreso. La contraseña requiere confirmación. El PIN de compras es el código de seis dígitos aceptado por Google Authenticator al iniciar la sesión; se mantiene hasta cerrarla o sustituirla. Las recargas toman el precio de la opción elegida y los servicios permiten capturar el importe. La API comprueba propiedad, PIN y saldo antes de procesar el pago. Los productos con referencia telefónica admiten exactamente diez dígitos. La leyenda del producto aparece en el resultado, el detalle del historial y el comprobante por correo.

La web mantiene el access token en memoria y renueva mediante una cookie `HttpOnly`. Envía credenciales del navegador, `X-GestoPago-Client: WEB` y el token `X-CSRF-TOKEN`. La API configura el origen permitido, HTTPS y las cookies. El móvil utiliza los tokens entregados por el servidor.

La renovación se coordina para evitar solicitudes simultáneas duplicadas. La sesión se comprueba cada 15 segundos mientras la aplicación está visible y al volver a ella. Si se cierra o reemplaza desde otro dispositivo, se regresa al inicio de sesión con un aviso.

Los errores `400` se relacionan con los campos; `401` y `403` se manejan según el contexto de acceso o autorización; `409` informa conflictos y `429` indica límites de solicitudes. El cliente HTTP respeta `Retry-After` cuando se recibe. Los errores de conexión, respuesta inválida o tiempo de espera muestran mensajes comprensibles y no repiten automáticamente un pago de resultado incierto.

## Pruebas

```powershell
flutter analyze
flutter test
```

Las pruebas cubren formularios, registro, catálogos, autenticación, sesión única, renovación, cuentas, pagos, historial y componentes de web y móvil. También comprueban texto ampliado, distintos tamaños de pantalla, solicitudes duplicadas y el manejo de respuestas de la API. La compilación web de producción y el transporte de cookies y CSRF se verificaron por separado.
