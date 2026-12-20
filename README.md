# CampusOS — guía paso a paso (Windows)

App Flutter para estudiantes: cursos, tareas, horario, materiales, campus, asistente y
**organización automática de archivos por curso** con respaldo opcional en la nube.
Todo se guarda en el teléfono (no necesita internet para funcionar).

---------------------------------------------------------------------------------------------
## PARTE 1 — Instalar las herramientas (una sola vez)

1. **Git**: https://git-scm.com/download/win → instalar con todo por defecto.
2. **Flutter SDK**: https://docs.flutter.dev/get-started/install/windows
   - Descarga el zip y descomprímelo en `C:\src\flutter` (NO en Archivos de Programa).
   - Agrega `C:\src\flutter\bin` a la variable PATH (Buscar "variables de entorno" → Path → Nuevo).
3. **Android Studio**: https://developer.android.com/studio → instalar. Ábrelo una vez y deja que
   descargue el Android SDK. Luego: *More Actions → SDK Manager → SDK Tools* y marca
   **Android SDK Command-line Tools** → Apply.
4. **VS Code**: https://code.visualstudio.com → instala la extensión **Flutter** (instala Dart sola).
5. Abre una terminal nueva (PowerShell) y ejecuta:
   ```
   flutter doctor --android-licenses     (escribe y + Enter a todo)
   flutter doctor
   ```
   Tiene que salir ✓ en Flutter y Android toolchain. (Chrome/Visual Studio pueden salir con ✗: no importan.)

---------------------------------------------------------------------------------------------
## PARTE 2 — Crear el proyecto y poner el código

1. En PowerShell, en la carpeta donde quieras trabajar (ej. `C:\proyectos`):
   ```
   flutter create --project-name campusos --org com.campusos campusos
   ```
2. Descomprime `campusos_flutter.zip`. Copia **todo su contenido** (carpetas `lib`, `test`, `tool`,
   `.github` y los archivos `pubspec.yaml`, `analysis_options.yaml`, `.gitignore`, `README.md`)
   dentro de `C:\proyectos\campusos`, **reemplazando** lo que ya existe.
   (Activa "Mostrar elementos ocultos" para ver `.github` y `.gitignore`.)
3. Abre la carpeta en VS Code: `code C:\proyectos\campusos` (o Archivo → Abrir carpeta).
4. En la terminal de VS Code (Ctrl + ñ):
   ```
   dart run tool/preparar_android.dart
   flutter pub get
   ```
   El primer comando agrega el permiso de internet y el nombre "CampusOS" al Android.

---------------------------------------------------------------------------------------------
## PARTE 3 — Probar la app

**En tu celular Android (recomendado, así funciona la cámara):**
1. Ajustes → Acerca del teléfono → toca 7 veces "Número de compilación" → activa *Opciones de desarrollador*
   → **Depuración USB**. Conéctalo por cable y acepta el aviso en el celular.
2. En VS Code abajo a la derecha elige tu celular, o en la terminal: `flutter devices` y luego `flutter run`.

**En emulador:** Android Studio → Device Manager → Create device → ejecútalo y luego `flutter run`.

Lista de prueba (para comprobar que todo funciona):
- Crear cuenta → entra a Inicio. Cerrar sesión → Iniciar sesión con la misma cuenta.
- Tareas: crear con fecha, tocar el círculo para completar, deslizar a la izquierda para borrar (hay "Deshacer").
- Horario: cambiar de semana/día, agregar clase con +, tocar una clase → editar/eliminar.
- Cursos: agregar curso con "Curso", entrar a uno, editar, finalizar, ordenar con el ícono de filtro.
- Botón + central → Archivos → "Foto / pizarra" y "Subir archivo": se guardan en la carpeta del curso;
  prueba subir un PDF llamado `base de datos guia.pdf` (se va solo a Base de Datos).
- Materiales: categorías, Por curso, Favoritos (estrella). Enlaces útiles: agregar y abrir.
- Campus: tocar pines, buscar, "Cómo llegar" abre Google Maps.
- Asistente: preguntas sugeridas. Avisos (campana): tareas por vencer.
- Perfil → Ajustes: editar datos, recordatorios, nube, restablecer datos de ejemplo.

---------------------------------------------------------------------------------------------
## PARTE 4 — Generar el APK en tu PC

```
flutter build apk --release
```
El archivo queda en: `build\app\outputs\flutter-apk\app-release.apk` (≈ 20-25 MB).

---------------------------------------------------------------------------------------------
## PARTE 5 — Subir a GitHub

1. Crea una cuenta en https://github.com y luego **New repository** → nombre `campusos`
   → Public o Private → **no** marques "Add README" → Create.
2. En la terminal de VS Code, dentro del proyecto:
   ```
   git init
   git add .
   git commit -m "CampusOS v1.0"
   git branch -M main
   git remote add origin https://github.com/TU_USUARIO/campusos.git
   git push -u origin main
   ```
   Si pide contraseña, GitHub exige un **token**: Settings → Developer settings → Personal access tokens
   → Tokens (classic) → Generate → marca `repo` y `workflow` → úsalo como contraseña.
   (Alternativa sin comandos: instala *GitHub Desktop* y usa "Add local repository" + "Publish".)
3. Al subir, GitHub compila **automáticamente** el APK (pestaña **Actions** del repositorio,
   workflow "Compilar APK", tarda ~6-10 min). Al terminar entra a esa ejecución → abajo,
   **Artifacts → campusos-apk** → descarga el zip y dentro está `app-release.apk`.
   También puedes lanzarlo a mano: Actions → Compilar APK → *Run workflow*.

---------------------------------------------------------------------------------------------
## PARTE 6 — Enviar el APK al ingeniero

1. Manda `app-release.apk` por WhatsApp (como documento), Google Drive o correo.
   Si el correo lo bloquea, comprímelo en .zip o súbelo a Drive y comparte el enlace.
2. Dile que en su Android: abre el archivo → permite **"Instalar apps de origen desconocido"** para esa app →
   Instalar. Si sale el aviso de Play Protect, toca "Instalar de todos modos" (el APK no está firmado
   para Play Store, es normal en entregas de prueba).
3. Comparte también el enlace del repositorio de GitHub con el código.
4. En la primera apertura debe **crear una cuenta** (se guarda solo en su teléfono) o usar
   "Entrar como invitado". Los datos de ejemplo ya vienen cargados.

---------------------------------------------------------------------------------------------
## OPCIONAL — Respaldo en la nube (Supabase, gratis)

1. https://supabase.com → New project. Storage → **New bucket** `campusos` (privado).
2. SQL Editor → ejecuta:
   ```sql
   create policy "campusos subir" on storage.objects for insert to anon
     with check (bucket_id = 'campusos');
   create policy "campusos leer" on storage.objects for select to anon
     using (bucket_id = 'campusos');
   create policy "campusos actualizar" on storage.objects for update to anon
     using (bucket_id = 'campusos');
   ```
3. Project Settings → API: copia **Project URL** y la clave **anon public**.
4. En la app: Perfil → Ajustes → **Respaldo en la nube** → pega URL, clave y bucket → Guardar.
   Desde ahí cada archivo nuevo se sube solo, y hay botón "Respaldar ahora".
   (Para producción real conviene agregar inicio de sesión con Supabase Auth y políticas por usuario.)

---------------------------------------------------------------------------------------------
## Problemas comunes

| Mensaje | Solución |
|---|---|
| `flutter` no se reconoce | Falta agregar `C:\src\flutter\bin` al PATH; abre una terminal nueva |
| `cmdline-tools component is missing` | Android Studio → SDK Manager → SDK Tools → Command-line Tools |
| `Android license status unknown` | `flutter doctor --android-licenses` |
| Gradle tarda mucho la primera vez | Es normal (descarga ~5-10 min) |
| `SDK location not found` | Abre Android Studio una vez y deja que termine de configurar el SDK |
| Errores rojos en el código | Copia el mensaje completo y mándaselo a Claude para corregirlo |
| La cámara no abre en emulador | Usa un celular real o "Elegir de la galería" |

Limitaciones actuales: cuentas y datos son **locales** (no hay servidor); no hay iPhone; el mapa es un
plano ilustrativo (el botón "Cómo llegar" usa Google Maps).
