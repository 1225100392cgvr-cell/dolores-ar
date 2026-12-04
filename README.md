# 📍 Dolores AR: realidad aumentada turística con TDD

**Actividad 6. Dolores AR** · Desarrollo de Aplicaciones Móviles · UTNG
Prof. Anastacio Rodríguez García · Alumno: Cristopher Gerardo Villanueva Ramírez

Levantas el teléfono en la Plaza Principal de Dolores Hidalgo y sobre la cámara aparecen etiquetas flotando: *Parroquia de Nuestra Señora de los Dolores, 61 m*, *Nieves del Jardín, 12 m*… Al girar, las etiquetas se desplazan; al tocar una, aprendes su historia; al acercarte a menos de 40 m, ganas un **sello en tu pasaporte turístico**. Toda la "magia" es trigonometría en Dart puro, construida con el ciclo **🔴 Rojo → 🟢 Verde → 🔵 Refactor**.

- **RA por ubicación:** GPS + brújula + cámara (Haversine, rumbo, diferencia angular, campo de visión).
- **RA de superficie:** un modelo 3D (`.glb`) sobre el piso con `model_viewer_plus` (Scene Viewer / Quick Look).
- **Modo demo:** te "teletransporta" a la plaza y un deslizador hace de brújula, para practicar en el salón (y en el emulador).

## Cómo ejecutar

```bash
flutter pub get
flutter test -r expanded   # todas las pruebas (sin GPS ni brújula)
flutter run                # en el emulador usa el "Modo demo"; en un teléfono real, "Explorar con GPS real"
```

Permisos en Android: `INTERNET`, `CAMERA`, `ACCESS_FINE_LOCATION`, `ACCESS_COARSE_LOCATION` (ubicación solo **mientras se usa la app**).

## Estructura

```
lib/
  dominio/       geo (distancia, rumbo, ángulos, campo de visión) · lugar · catalogo (7 lugares)
                 motor_ar (¿qué se ve y dónde?) · pasaporte (sellos) · fuentes (contratos) · excepciones
  datos/         fuentes_reales (geolocator + flutter_compass) · fuentes_simuladas (modo demo)
  presentacion/  ar_viewmodel · fondo_camara · pantalla_ar · pantalla_modelo3d · pantalla_inicio
  main.dart
test/            ayudas_geo · geo_test · motor_ar_test · pasaporte_test · ar_viewmodel_test
integration_test/capturas_test.dart   recorrido del modo demo en el emulador con capturas
```

---

## Pruebas por fase (ejecutadas en el cmd)

Cada fase se ejecutó en la terminal de Windows con `flutter test -r expanded`. En la fase **roja** la prueba se corre con el archivo de producción vacío (`// TODO: falta implementar`) y falla; en la **verde** se corre con el código implementado y pasa.

### Fase 1. Geometría de la Tierra (`test/geo_test.dart`)

Haversine (1° de latitud ≈ 111.2 km, triángulo 3-4-5), rumbo a los 4 puntos cardinales, `normalizar360`, `diferenciaAngular` por el camino corto (el salto 359° → 1°), suavizado circular de la brújula, nombres cardinales, campo de visión y formato de distancias.

**🔴 Fase roja**

![Fase 1 roja](capturas/fases/fase_01_roja.png)

**🟢 Fase verde**

![Fase 1 verde](capturas/fases/fase_01_verde.png)

### Fase 2. El motor de realidad aumentada (`test/motor_ar_test.dart`)

Lugar al frente en el centro, a 90° no aparece, al girar aparece, cruce del 0°/360°, radio máximo, orden de lejos a cerca, escala y profundidad, campo de visión más ancho y el reto del filtro por categorías.

**🔴 Fase roja**

![Fase 2 roja](capturas/fases/fase_02_roja.png)

**🟢 Fase verde**

![Fase 2 verde](capturas/fases/fase_02_verde.png)

### Fase 3. El pasaporte turístico (`test/pasaporte_test.dart`)

Sello a menos de 40 m (incluido el borde exacto), una sola vez por lugar, y progreso.

**🔴 Fase roja**

![Fase 3 roja](capturas/fases/fase_03_roja.png)

**🟢 Fase verde**

![Fase 3 verde](capturas/fases/fase_03_verde.png)

### Fase 4. El ViewModel con fuentes falsas (`test/ar_viewmodel_test.dart`)

Esperando GPS y brújula, cálculo de visibles, giro con suavizado, primera lectura tal cual, sello una sola vez, mensajes amables y sin detalles internos, notificaciones a la pantalla.

**🔴 Fase roja**

![Fase 4 roja](capturas/fases/fase_04_roja.png)

**🟢 Fase verde**

![Fase 4 verde](capturas/fases/fase_04_verde.png)

### Fase 5. Todas las pruebas juntas

![Todas las pruebas](capturas/fases/fase_05_verde.png)

---

## App corriendo en el emulador

El emulador no tiene brújula ni GPS real, así que el recorrido usa el **modo demo** (fuentes simuladas) con el fondo degradado en lugar de la cámara.

<!-- APP_INICIO -->
Capturas tomadas en el emulador de Android con `flutter drive` (prueba de integraci&oacute;n `integration_test/capturas_test.dart`, que recorre la app y toma una foto de cada pantalla).

**La app abierta en el emulador**

<img src="capturas/app/00_emulador.png" width="380">

| | | |
|:-:|:-:|:-:|
| <img src="capturas/app/01_inicio_y_pasaporte.png" width="230"><br>Inicio y pasaporte | <img src="capturas/app/02_mirando_al_norte_sello_conseguido.png" width="230"><br>Mirando al norte sello conseguido | <img src="capturas/app/03_mirando_al_noroeste.png" width="230"><br>Mirando al noroeste |
| <img src="capturas/app/04_mirando_al_sureste.png" width="230"><br>Mirando al sureste | <img src="capturas/app/05_detalle_de_la_parroquia.png" width="230"><br>Detalle de la parroquia | <img src="capturas/app/06_pasaporte_con_sellos.png" width="230"><br>Pasaporte con sellos |

**La prueba de integraci&oacute;n ejecutada desde el cmd**

![Prueba de integraci&oacute;n en el cmd](capturas/app/prueba_integracion_cmd.png)

<!-- APP_FIN -->

---

## Checklist de calidad

- [x] Toda la matemática vive en `dominio/` y no importa Flutter ni plugins
- [x] Hay pruebas para cada regla: distancia, rumbo, cruce del norte, campo de visión, orden, sellos y errores
- [x] Las fuentes de GPS y brújula son contratos: se pueden simular y probar
- [x] Existe un modo demo que funciona sin GPS ni brújula
- [x] La app no se rompe sin cámara, sin permiso o sin brújula
- [x] Se cancelan las suscripciones y se libera la cámara en `dispose()`
- [x] Se pide el permiso mínimo (ubicación solo mientras se usa la app)
- [x] Los errores inesperados muestran un mensaje genérico
- [x] Hay aviso de seguridad física y alternativa sin cámara (la lista de lugares)
