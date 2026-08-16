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
      __init__.py           Fábrica de la app: crea Flask y registra los controladores
      db.py                 Conexión a Oracle y llamadas a los paquetes PL/SQL
      controllers/          Controladores (rutas HTTP, sin lógica de negocio)
         rutas_generales.py   Página de inicio
         rutas_estudiantes.py /estudiantes*
         rutas_secciones.py   /secciones*
         rutas_becas.py       /becas*
         rutas_acceso.py      /acceso*
         rutas_usuarios.py    /usuarios*
      models/               Modelos: una función pública por llamada PL/SQL
      templates/            Vistas HTML
      requirements.txt      Librerías necesarias
   database/
      01_tablas.sql         Tablas
      02_secuencias_triggers.sql
      03_vistas.sql         Vistas
      04_funciones.sql      Funciones
      05_paquetes.sql       Paquetes PL/SQL
      06_datos_prueba.sql   Datos de prueba
```

---

## Arquitectura

Toda la lógica de negocio vive en la base de datos, dentro de paquetes PL/SQL.
La aplicación en Python **no ejecuta ninguna sentencia SQL directa**: solo llama
procedimientos y funciones almacenadas.

| En la base de datos | |
|---|---|
| Paquetes | `PKG_ESTUDIANTE`, `PKG_SECCION`, `PKG_BECA`, `PKG_ACCESO`, `PKG_USUARIO_ROL`, `PKG_ESTADO`, `PKG_TIPOS` |
| Funciones | `FN_TIENE_BECA_ACTIVA`, `FN_YA_INGRESO_HOY`, `FN_VALIDAR_LOGIN`, `FN_NOMBRE_COMPLETO_ESTUDIANTE`, y otras |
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
