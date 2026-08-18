import sql from 'mssql';
import { Habit } from '../../domain/entities/Habit';
import { HabitRepository } from '../../domain/repositories/HabitRepository';

export class SQLHabitRepository implements HabitRepository {
  async save(habit: Habit): Promise<Habit> {
    const request = new sql.Request();
    request.input('userId', sql.Int, habit.userId);
    request.input('categoryId', sql.Int, habit.categoryId);
    request.input('name', sql.VarChar, habit.name);
    request.input('icon', sql.VarChar, habit.icon);
    request.input('colorHex', sql.VarChar, habit.colorHex);
    request.input('frequency', sql.VarChar, habit.frequency);
    request.input('reminderTime', sql.VarChar, habit.reminderTime || null);
    request.input('customDays', sql.VarChar, habit.customDays || null); 

    const query = `
      INSERT INTO Habits (user_id, category_id, name, icon, color_hex, frequency, reminder_time, custom_days) 
      OUTPUT INSERTED.id, INSERTED.created_at
      VALUES (@userId, @categoryId, @name, @icon, @colorHex, @frequency, @reminderTime, @customDays)
    `;
    
    const result = await request.query(query);
    habit.id = result.recordset[0].id;
    habit.createdAt = result.recordset[0].created_at;
    return habit;
  }

  async findByUserId(userId: number): Promise<Habit[]> {
    const request = new sql.Request();
    request.input('userId', sql.Int, userId);
    
    // 👈 CAMBIO EN LA CONSULTA: Extraemos la hora limpia
    const query = `
      SELECT *, 
             CONVERT(varchar(8), reminder_time, 108) AS reminder_time_clean 
      FROM Habits 
      WHERE user_id = @userId
    `;
    const result = await request.query(query);
    
    return result.recordset.map(row => new Habit(
      row.id, row.user_id, row.category_id, row.name, row.icon, 
      row.color_hex, row.frequency, 
      row.reminder_time_clean, // 👈 CAMBIO EN EL MAPEO: Usamos la columna limpia
      row.created_at, row.custom_days 
    ));
  }

  async findById(id: number): Promise<Habit | null> {
    const request = new sql.Request();
    request.input('id', sql.Int, id);

    // 👈 CAMBIO EN LA CONSULTA: Extraemos la hora limpia aquí también
    const query = `
      SELECT *, 
             CONVERT(varchar(8), reminder_time, 108) AS reminder_time_clean 
      FROM Habits 
      WHERE id = @id
    `;
    const result = await request.query(query);
    if (result.recordset.length === 0) return null;

    const row = result.recordset[0];
    return new Habit(
      row.id, row.user_id, row.category_id, row.name, row.icon,
      row.color_hex, row.frequency, 
      row.reminder_time_clean, // 👈 CAMBIO EN EL MAPEO: Usamos la columna limpia
      row.created_at,
      row.custom_days 
    );
  }

  async update(habit: Habit): Promise<Habit> {
    const request = new sql.Request();
    request.input('id', sql.Int, habit.id);
    request.input('categoryId', sql.Int, habit.categoryId);
    request.input('name', sql.VarChar, habit.name);
    request.input('icon', sql.VarChar, habit.icon);
    request.input('colorHex', sql.VarChar, habit.colorHex);
    request.input('frequency', sql.VarChar, habit.frequency);
    request.input('reminderTime', sql.VarChar, habit.reminderTime || null);
    request.input('customDays', sql.VarChar, habit.customDays || null);

    const query = `
      UPDATE Habits 
      SET category_id = @categoryId,
          name = @name,
          icon = @icon,
          color_hex = @colorHex,
          frequency = @frequency,
          reminder_time = @reminderTime,
          custom_days = @customDays
      WHERE id = @id
    `;

    await request.query(query);
    return habit;
  }

  async delete(id: number): Promise<boolean> {
    const request = new sql.Request();
    request.input('id', sql.Int, id);

    const result = await request.query('DELETE FROM Habits WHERE id = @id');
    return (result.rowsAffected[0] ?? 0) > 0;
  }
}