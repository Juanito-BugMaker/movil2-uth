# 🚀 Algoritmia - Proyecto Full-Stack (iOS + Node.js)

¡Hola! 👋 Si estás leyendo esto, probablemente acabas de clonar este repositorio en una nueva Mac y quieres volver a correr el proyecto. Sigue estos pasos al pie de la letra y estarás programando en 5 minutos.

## 🛠️ Requisitos Previos
Asegúrate de tener instalado en tu Mac:
1. **Xcode** (para compilar la app de iOS).
2. **Node.js** (para correr la API).
3. **Colima y Docker** (para correr SQL Server y n8n).

---

## 💻 1. Levantar la Base de Datos y n8n (Docker)
Antes de prender la API, necesitamos que la base de datos esté viva.
1. Abre tu terminal e inicia el motor virtual:
   `colima start`
2. Enciende los contenedores de SQL Server y n8n:
   `docker start sql_server_mac n8n`
*(Nota: Si usaste otros nombres para tus contenedores, búscalos usando `docker ps -a`)*.

---

## ⚙️ 2. Configurar el Backend (¡NO OLVIDES EL .ENV!)
Como ignoramos la carpeta `node_modules` y el archivo `.env` por seguridad, tienes que reconstruirlos.

1. Entra a la carpeta del backend:
   `cd Backend`
2. Instala todas las dependencias:
   `npm install`
3. **⚠️ EL PASO MÁS IMPORTANTE:** Crea un archivo llamado `.env` en la raíz de la carpeta `Backend`. Si no lo haces, la API no sabrá cómo conectarse a la base de datos. Pega esto adentro (asegúrate de poner tu contraseña real de SQL Server):

   # Configuración del Servidor
   PORT=3000

   # Configuración de Base de Datos (SQL Server en Docker)
   DB_USER=sa
   DB_PASSWORD=TuPasswordSecretoAqui123
   DB_SERVER=localhost
   DB_DATABASE=AlgoritmiaDB

4. Arranca el servidor:
   `npm run dev`
*(Deberías ver en consola que está conectado al puerto 3000 y a la base de datos).*

---

## 📱 3. Arrancar la App (iOS)
1. Ve a la carpeta `iOS/Algoritmia`.
2. Haz doble clic en el archivo `Algoritmia.xcodeproj` para abrirlo en Xcode.
3. Selecciona un simulador (ej. iPhone 15 Pro).
4. Presiona `Cmd + R` para compilar y correr.

---

## 🤖 4. Las Notificaciones de Telegram (n8n)
Si quieres probar que al crear un hábito te llegue el mensaje a Telegram:
1. Asegúrate de que el contenedor de `n8n` esté encendido.
2. Entra a http://localhost:5678 en tu navegador.
3. Activa tu workflow o pon el nodo Webhook en modo "Listen for test event".
4. En tu app (en la pestaña de Perfil), asegúrate de haber guardado tu **Chat ID** de Telegram.

---

### 🚨 Posibles Errores Comunes
* **La API dice que no se puede conectar a la BD:** Verifica que Colima esté encendido (`colima status`).
* **El XP no sube en la app:** Recuerda que la tabla `Users` en SQL Server debe tener la columna `last_log_date`. Si no la tiene, córrele un `ALTER TABLE Users ADD last_log_date DATE;` en DBeaver.
