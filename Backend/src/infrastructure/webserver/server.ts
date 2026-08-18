import express from 'express';
import sql from 'mssql';
import dotenv from 'dotenv';

import { SQLUserRepository } from '../repositories/SQLUserRepository';
import { RegisterUser } from '../../application/use-cases/RegisterUser';
import { LoginUser } from '../../application/use-cases/LoginUser';
import { AuthController } from './controllers/AuthController';

import { SQLHabitRepository } from '../repositories/SQLHabitRepository';
import { CreateHabit } from '../../application/use-cases/CreateHabit';
import { GetHabits } from '../../application/use-cases/GetHabits';
import { UpdateHabit } from '../../application/use-cases/UpdateHabit';
import { DeleteHabit } from '../../application/use-cases/DeleteHabit';
import { HabitController } from './controllers/HabitController';

import { SQLHabitLogRepository } from '../repositories/SQLHabitLogRepository';
import { ToggleHabitLog } from '../../application/use-cases/ToggleHabitLog';
import { GetHabitHistory } from '../../application/use-cases/GetHabitHistory';
import { HabitLogController } from './controllers/HabitLogController';

import { SQLCategoryRepository } from '../repositories/SQLCategoryRepository';
import { GetCategories } from '../../application/use-cases/GetCategories';
import { CategoryController } from './controllers/CategoryController';

dotenv.config();

const app = express();
app.use(express.json());

const dbConfig: sql.config = {
  user: process.env.DB_USER || 'sa',
  password: process.env.DB_PASSWORD || 'ClaseSQL2026!',
  server: process.env.DB_SERVER || '127.0.0.1',
  port: parseInt(process.env.DB_PORT || '1433', 10),
  database: process.env.DB_NAME || 'algoritmia_db',
  options: {
    encrypt: true,
    trustServerCertificate: true
  },
  connectionTimeout: 5000,
  requestTimeout: 5000
};

// --- 1. Auth ---
const userRepository = new SQLUserRepository();
const registerUser = new RegisterUser(userRepository);
const loginUser = new LoginUser(userRepository);
// 👇 Inyectamos userRepository como 3er parámetro
const authController = new AuthController(registerUser, loginUser, userRepository);

// --- 2. Hábitos ---
const habitRepository = new SQLHabitRepository();
const createHabit = new CreateHabit(habitRepository);
const getHabits = new GetHabits(habitRepository);
const updateHabit = new UpdateHabit(habitRepository);
const deleteHabit = new DeleteHabit(habitRepository);
const habitController = new HabitController(
  createHabit,
  getHabits,
  updateHabit,
  deleteHabit,
  userRepository 
);

// --- 3. HabitLogs (Tracking) ---
const habitLogRepository = new SQLHabitLogRepository();
const toggleHabitLog = new ToggleHabitLog(habitLogRepository);
const getHabitHistory = new GetHabitHistory(habitLogRepository);
const habitLogController = new HabitLogController(toggleHabitLog, getHabitHistory);

// --- 4. Categorías ---
const categoryRepository = new SQLCategoryRepository();
const getCategories = new GetCategories(categoryRepository);
const categoryController = new CategoryController(getCategories);

// ==========================================
// 🚀 ENDPOINTS DE LA API
// ==========================================

// Auth
app.post('/api/auth/register', authController.register.bind(authController));
app.post('/api/auth/login', authController.login.bind(authController));
// 👇 NUEVA RUTA PARA GUARDAR TELEGRAM
app.put('/api/auth/:id/telegram', authController.updateTelegramChatId.bind(authController));

// Hábitos
app.post('/api/habits', habitController.create.bind(habitController));
app.get('/api/habits/:userId', habitController.getByUser.bind(habitController));
app.put('/api/habits/:id', habitController.update.bind(habitController));
app.delete('/api/habits/:id', habitController.delete.bind(habitController));

// Tracking (HabitLogs)
app.post('/api/habits/toggle', habitLogController.toggle.bind(habitLogController));
app.get('/api/habits/history/:habitId', habitLogController.getHistory.bind(habitLogController));

// Endpoint de prueba (Webhook)
app.post('/api/habits/send-test-reminder', habitController.sendTestReminder.bind(habitController));

// Categorías
app.get('/api/categories', categoryController.getAll.bind(categoryController));


const PORT = process.env.PORT || 3000;

sql.connect(dbConfig).then(() => {
  console.log('✅ Conectado a SQL Server exitosamente');
  app.listen(PORT, () => {
    console.log(`🚀 API corriendo en http://localhost:${PORT}`);
  });
}).catch(err => {
  console.error('❌ Error conectando a la base de datos:', err);
});