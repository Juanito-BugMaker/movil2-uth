import sql from 'mssql';
import { HabitLog } from '../../domain/entities/HabitLog';
import { HabitLogRepository } from '../../domain/repositories/HabitLogRepository';

export class SQLHabitLogRepository implements HabitLogRepository {
  async findByHabitAndDate(habitId: number, logDate: string): Promise<HabitLog | null> {
    const request = new sql.Request();
    request.input('habitId', sql.Int, habitId);
    request.input('logDate', sql.Date, logDate);

    const result = await request.query(
      'SELECT * FROM HabitLogs WHERE habit_id = @habitId AND log_date = @logDate'
    );

    if (result.recordset.length === 0) return null;

    const row = result.recordset[0];
    const dateFormatted = new Date(row.log_date).toISOString().split('T')[0];
    return new HabitLog(row.id, row.habit_id, dateFormatted, Boolean(row.is_completed));
  }

  async save(habitLog: HabitLog): Promise<HabitLog> {
    const request = new sql.Request();
    request.input('habitId', sql.Int, habitLog.habitId);
    request.input('logDate', sql.Date, habitLog.logDate);
    request.input('isCompleted', sql.Bit, habitLog.isCompleted ? 1 : 0);

    const query = `
      INSERT INTO HabitLogs (habit_id, log_date, is_completed)
      OUTPUT INSERTED.id
      VALUES (@habitId, @logDate, @isCompleted)
    `;

    const result = await request.query(query);
    habitLog.id = result.recordset[0].id;
    return habitLog;
  }

  async toggleCompletion(habitId: number, logDate: string): Promise<{ log: HabitLog; isCompleted: boolean }> {
    const existing = await this.findByHabitAndDate(habitId, logDate);

    if (existing) {
      const newStatus = !existing.isCompleted;
      const request = new sql.Request();
      request.input('id', sql.Int, existing.id);
      request.input('isCompleted', sql.Bit, newStatus ? 1 : 0);

      await request.query('UPDATE HabitLogs SET is_completed = @isCompleted WHERE id = @id');
      existing.isCompleted = newStatus;
      return { log: existing, isCompleted: newStatus };
    } else {
      const newLog = new HabitLog(null, habitId, logDate, true);
      const savedLog = await this.save(newLog);
      return { log: savedLog, isCompleted: true };
    }
  }

  async findByHabitId(habitId: number): Promise<HabitLog[]> {
    const request = new sql.Request();
    request.input('habitId', sql.Int, habitId);

    const result = await request.query(
      'SELECT * FROM HabitLogs WHERE habit_id = @habitId ORDER BY log_date DESC'
    );

    return result.recordset.map(row => {
      const dateFormatted = new Date(row.log_date).toISOString().split('T')[0];
      return new HabitLog(row.id, row.habit_id, dateFormatted, Boolean(row.is_completed));
    });
  }

// 👈 NUEVO: Reemplaza a updateUserProgress
  async updateUserProgress(userId: number): Promise<void> {
    const request = new sql.Request();
    request.input('userId', sql.Int, userId);

    // 🔥 FIX: Usamos COALESCE para evitar que valores NULL rompan la suma de XP y Racha
    const query = `
      DECLARE @today DATE = CAST(GETDATE() AS DATE);
      DECLARE @yesterday DATE = DATEADD(day, -1, @today);
      
      UPDATE Users
      SET 
          current_streak = CASE 
              WHEN last_log_date = @yesterday THEN COALESCE(current_streak, 0) + 1
              WHEN last_log_date = @today THEN COALESCE(current_streak, 0)
              ELSE 1 
          END,
          last_log_date = @today,
          total_xp = COALESCE(total_xp, 0) + 10,
          level = 1 + ((COALESCE(total_xp, 0) + 10) / 100)
      WHERE id = @userId;
    `;
    
    try {
        await request.query(query);
        console.log(`✅ Progreso actualizado para el usuario ${userId} en SQL Server`);
    } catch (error) {
        console.error("❌ Error actualizando XP y Racha en SQL Server:", error);
        throw error; // Lanzamos el error para que el controlador lo atrape y avise a Swift
    }
  }
}