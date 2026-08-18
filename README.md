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

---

## 🗄️ 5. Script Final de la Base de Datos (SQL Server)
Si levantas el contenedor de Docker desde cero, tu base de datos estará vacía. Abre **DBeaver**, conéctate a tu base de datos `AlgoritmiaDB` y ejecuta este script exacto para crear todas las tablas con la estructura final que necesita la API:

```sql
-- 1. Tabla de Usuarios (Con sistema de XP y Rachas)
CREATE TABLE Users (
    id INT IDENTITY(1,1) PRIMARY KEY,
    username VARCHAR(255) NOT NULL,
    email VARCHAR(255) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    telegram_chat_id VARCHAR(100),
    total_xp INT DEFAULT 0,
    level INT DEFAULT 1,
    current_streak INT DEFAULT 0,
    last_log_date DATE
);

-- 2. Tabla de Categorías (Salud, Mente, Trabajo, Código, etc.)
CREATE TABLE Categories (
    id INT IDENTITY(1,1) PRIMARY KEY,
    name VARCHAR(100) NOT NULL
);

-- (Opcional) Insertar categorías por defecto
INSERT INTO Categories (name) VALUES ('Salud'), ('Mente'), ('Trabajo'), ('Código');

-- 3. Tabla de Hábitos
CREATE TABLE Habits (
    id INT IDENTITY(1,1) PRIMARY KEY,
    user_id INT FOREIGN KEY REFERENCES Users(id) ON DELETE CASCADE,
    category_id INT FOREIGN KEY REFERENCES Categories(id),
    name VARCHAR(255) NOT NULL,
    frequency VARCHAR(50) NOT NULL,
    icon VARCHAR(50),
    color_hex VARCHAR(20)
);

-- 4. Tabla de Registros Diarios (El historial de checks)
CREATE TABLE HabitLogs (
    id INT IDENTITY(1,1) PRIMARY KEY,
    habit_id INT FOREIGN KEY REFERENCES Habits(id) ON DELETE CASCADE,
    log_date DATE NOT NULL,
    is_completed BIT DEFAULT 0
);
