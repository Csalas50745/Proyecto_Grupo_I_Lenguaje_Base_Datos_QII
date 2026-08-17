# Sistema de Control de Acceso al Comedor

Proyecto del **Grupo 4** — Lenguaje de Base de Datos II
Aplicación web en **Python (Flask)** conectada a **Oracle Autonomous Database** en Oracle Cloud.

Sistema digital para el control de acceso al comedor en colegios de Costa Rica: registro de
estudiantes, secciones, becas, control de ingreso diario y administración de usuarios y roles.

---

## Cómo ejecutarlo

### Windows

1. Descarga el proyecto (botón verde **Code → Download ZIP**, o `git clone`).
2. Si lo descargaste como ZIP, **descomprímelo** (no lo ejecutes desde dentro del ZIP).
3. Doble clic en **`run.bat`**.

Eso es todo. El navegador se abre solo con la aplicación funcionando.

### Mac o Linux

```bash
chmod +x run.sh
./run.sh
```

---

## Qué hace el script automáticamente

No hay que instalar ni configurar nada a mano. `run.bat` / `run.sh` se encarga de:

1. Buscar Python en la computadora (y decirte cómo instalarlo si no está).
2. Crear un entorno virtual aislado, para no ensuciar tu Python del sistema.
3. Instalar las librerías necesarias (Flask, oracledb, python-dotenv).
4. Conectarse a la base de datos en Oracle Cloud y avisar si algo falla.
5. Buscar un puerto libre y abrir el navegador.

La primera vez tarda 1 o 2 minutos porque descarga las librerías.
Las siguientes veces arranca en segundos.

**Único requisito previo:** tener Python 3.9 o superior.
Si no lo tienes, el script te muestra el enlace y las instrucciones. Al instalarlo en Windows,
es importante marcar la casilla **"Add python.exe to PATH"** en la primera pantalla.

---

## Cómo entrar al sistema

Al abrirse la aplicación aparece la pantalla de ingreso, con dos formas de entrar.

### Con una cuenta

Cada persona entra con su propio usuario, guardado en la tabla `USUARIO`. Las cuentas
de prueba que ya vienen cargadas son:

| Usuario | Contraseña | Rol | Puede |
|---|---|---|---|
| `admin` | `Admin#2026` | Administrador | Todo |
| `operador1` | `Oper#2026` | Operador | Todo |

Administrador y Operador tienen hoy el mismo alcance. La diferencia está registrada en la
base (tablas `PERMISO` y `ROL_PERMISO`) para cuando se quieran separar los permisos.

Entrar con cuenta importa además por una razón concreta: cuando se registra un ingreso al
comedor, la columna `ACCESO_COMEDOR.id_usuario` guarda **quién** lo registró. Es el
registro de auditoría del sistema.

### Como visitante

El botón **«Continuar como visitante»** permite conocer el sistema sin credenciales. Es un
modo de **solo consulta**:

| El visitante ve | El visitante no ve |
|---|---|
| Inicio | Módulo de Estudiantes (dirección, teléfono, fecha de nacimiento de menores) |
| Secciones | Módulo de Usuarios |
| Becas | Control de acceso (registrar ingresos) |
| Ingresos del día (carné y nombre) | Quién registró cada ingreso |

La restricción se aplica en el servidor, en `app/__init__.py`, comparando la ruta pedida
contra la lista de `app/seguridad.py`. Los botones escondidos en las plantillas son solo
prolijidad: aunque alguien construya la petición a mano, el servidor la rechaza. Un
visitante tampoco puede enviar formularios, porque solo se le permite el método GET.

### Cómo se guardan las contraseñas

En la tabla `USUARIO` **no hay contraseñas legibles**. Se guarda el resultado de
`FN_HASH_CONTRASENA`, que aplica SHA-256 con `STANDARD_HASH` y ocupa 64 caracteres
hexadecimales. La comparación la hace `PKG_USUARIO_ROL.sp_autenticar` dentro de la base:
la aplicación nunca ve la contraseña guardada, y si el ingreso falla no se le dice si
falló el usuario o la contraseña.

Antes de resumirla, la contraseña se mezcla con el nombre de usuario. Eso evita que dos
personas con la misma contraseña terminen con el mismo resguardo, sin agregar una columna
nueva a la tabla. **Un sistema en producción usaría algo más fuerte:** un valor aleatorio
distinto por usuario (*salt*) guardado en su propia columna, y una función lenta y pensada
para contraseñas como bcrypt o Argon2 en lugar de SHA-256, que es rápida a propósito y por
eso más fácil de atacar por fuerza bruta.

Si la base **ya existía** con las contraseñas en texto plano, se corre una sola vez:

```
database/07_migrar_contrasenas.sql
```

Convierte las que falten y se puede correr de nuevo sin daño: las que ya están resumidas
quedan fuera. En una instalación desde cero no hace falta, porque `06_datos_prueba.sql`
inserta a través de `sp_usuario_insertar`, que ya resume la contraseña.

---

## 🎨 Diseño UI Moderno (v2.0)

El proyecto ha sido completamente rediseñado con una **interfaz moderna y dinámica** inspirada en estándares contemporáneos de empresas como P&G.

### Paleta de Colores

```
#374059  → Azul oscuro (Primario)
#DFC6CC  → Rosa claro (Acentos)
#E9D1CC  → Rosa melocotón (Acentos secundarios)
#C58B7E  → Marrón rosado (Detalles)
```

### Características Visuales

✨ **Header & Navegación**
- Navbar con efecto glassmorphism y blur backdrop
- Barra superior con gradiente elegante
- Usuario con badge moderno tipo "pill"
- Logo con icono circular animado

🎯 **Componentes**
- Tarjetas con hover elevation (-6px)
- Botones con gradientes y efecto shine
- Formularios con sombra interior sutil
- Alertas con animación de entrada
- Tablas con hover background

🌊 **Animaciones**
- Fade in up en carga (0.5s)
- Transiciones smooth (0.3s cubic-bezier)
- Hover effects con transform
- Heartbeat en footer
- Scroll behavior suave

📱 **Responsive**
- Tipografía fluida con `clamp()`
- Breakpoints adaptados para mobile
- Padding/margin adaptativos
- Menú colapsible mejorado

### Ver el Diseño

1. **Interactivo:** Abre `proyecto_comedor/app/static/css/paleta.html`
2. **Ejecutando:** `run.bat` o `run.sh` y navega por el sistema
3. **Documentación:** Lee `GUIA_NUEVO_DISEÑO.md` y `NUEVO_DISEÑO_UI.md`

---

## Sobre la base de datos

**No hay que instalar Oracle ni ejecutar ningún script SQL.** La base ya está creada y
funcionando en Oracle Cloud, con las tablas, los datos de prueba y toda la lógica cargada.

El wallet de conexión viene incluido en `proyecto_comedor/wallet/`, así que la conexión
funciona apenas se clona el repositorio.

Los scripts de la carpeta `database/` están ahí como documentación y respaldo del trabajo
de base de datos. Solo se necesitan si hubiera que reconstruir el esquema desde cero.

---

## Estructura del proyecto

```
run.bat                     Arranque en Windows  <-- empieza aquí
run.sh                      Arranque en Mac/Linux
proyecto_comedor/
   iniciar.py               Lanzador: verifica conexión y abre el navegador
   .env                     Datos de conexión a Oracle
   wallet/                  Credenciales del wallet de Oracle Cloud
   app/
      __init__.py           Fábrica de la app: crea Flask, registra los controladores
                            y aplica el control de acceso antes de cada petición
      seguridad.py          Política de acceso: qué puede ver cada modo
      db.py                 Conexión a Oracle y llamadas a los paquetes PL/SQL
      controllers/          Controladores (rutas HTTP, sin lógica de negocio)
         rutas_generales.py   Página de inicio, ingreso y salida
         rutas_estudiantes.py /estudiantes*
         rutas_secciones.py   /secciones*
         rutas_becas.py       /becas*
         rutas_acceso.py      /acceso*
         rutas_usuarios.py    /usuarios*
      models/               Modelos: una función pública por llamada PL/SQL
      templates/            Vistas HTML
      static/               Hoja de estilos y scripts del navegador
      requirements.txt      Librerías necesarias
   database/
      01_tablas.sql         Tablas
      02_secuencias_triggers.sql
      03_vistas.sql         Vistas
      04_funciones.sql      Funciones
      05_paquetes.sql       Paquetes PL/SQL
      06_datos_prueba.sql   Datos de prueba
      07_migrar_contrasenas.sql   Solo para una base que ya existía con
                                  contraseñas en texto plano
```

---

## Arquitectura

Toda la lógica de negocio vive en la base de datos, dentro de paquetes PL/SQL.
La aplicación en Python **no ejecuta ninguna sentencia SQL directa**: solo llama
procedimientos y funciones almacenadas.

| En la base de datos | |
|---|---|
| Paquetes | `PKG_ESTUDIANTE`, `PKG_SECCION`, `PKG_BECA`, `PKG_ACCESO`, `PKG_USUARIO_ROL`, `PKG_ESTADO`, `PKG_TIPOS` |
| Funciones | `FN_TIENE_BECA_ACTIVA`, `FN_YA_INGRESO_HOY`, `FN_HASH_CONTRASENA`, `FN_VALIDAR_LOGIN`, `FN_NOMBRE_COMPLETO_ESTUDIANTE`, y otras |
| Vistas | `V_ACCESOS_HOY`, `V_BECAS_VIGENTES`, `V_ESTUDIANTES_SIN_BECA`, y otras |

Ejemplo de cómo la aplicación consulta los datos:

```python
filas = db.call_proc_cursor("PKG_ESTUDIANTE.sp_listar", [])
```

---

## Si algo sale mal

| Qué ves | Qué hacer |
|---|---|
| "Falta instalar Python" | Instálalo desde python.org y marca **"Add python.exe to PATH"** |
| "No se pudo conectar con la base de datos" | Revisa tu internet. Algunas redes de universidad bloquean el puerto 1522; prueba con los datos del celular |
| "No se pudieron instalar las dependencias" | Borra la carpeta `proyecto_comedor/.venv` y vuelve a ejecutar `run.bat` |
| El navegador no se abre | Copia la dirección que aparece en la ventana negra y pégala en el navegador |
| Cualquier otra cosa rara | Borra `proyecto_comedor/.venv` y ejecuta `run.bat` de nuevo. Resuelve casi todo |

---

## Nota sobre las credenciales

El wallet y el archivo `.env` están incluidos en el repositorio a propósito, para que el
proyecto corra sin pasos manuales. Es una decisión tomada para facilitar la entrega
académica, pero **no es la práctica correcta en un proyecto real**: cualquiera con acceso
al repositorio puede conectarse a la base de datos.

En un entorno profesional, estas credenciales se manejan fuera del código (variables de
entorno del servidor, o servicios como Oracle Vault o AWS Secrets Manager).

Al terminar el curso conviene cambiar la contraseña del usuario `COMEDOR_APP` desde la
consola de Oracle Cloud.

Lo mismo vale para las cuentas de la aplicación (`admin`, `operador1`): son cuentas de
prueba y sus contraseñas están escritas en este README, que cualquiera puede leer. Si el
sistema llegara a usarse de verdad, habría que crear cuentas nuevas desde el módulo de
Usuarios, borrar estas, y poner un `SECRET_KEY` propio en el `.env` — esa clave es la que
firma la cookie de sesión, y ahora la cookie dice quién inició sesión y con qué rol.
