import sql from 'mssql';
import { User } from '../../domain/entities/User';
import { UserRepository } from '../../domain/repositories/UserRepository';

export class SQLUserRepository implements UserRepository {
  async findByEmail(email: string): Promise<User | null> {
    const request = new sql.Request();
    request.input('email', sql.VarChar, email);
    
    const result = await request.query('SELECT * FROM Users WHERE email = @email');
    
    if (result.recordset.length === 0) return null;
    
    const row = result.recordset[0];
    const user = new User(row.id, row.username, row.email, row.password_hash, row.level, row.total_xp, row.created_at);
    (user as any).currentStreak = row.current_streak;
    (user as any).telegramChatId = row.telegram_chat_id;
    return user;
  }

  async findById(id: number): Promise<User | null> {
    const request = new sql.Request();
    request.input('id', sql.Int, id);

    const result = await request.query('SELECT * FROM Users WHERE id = @id');

    if (result.recordset.length === 0) return null;

    const row = result.recordset[0];
    const user = new User(row.id, row.username, row.email, row.password_hash, row.level, row.total_xp, row.created_at);
    (user as any).currentStreak = row.current_streak;
    (user as any).telegramChatId = row.telegram_chat_id; 
    return user;
  }

  async save(user: User): Promise<User> {
    const request = new sql.Request();
    request.input('username', sql.VarChar, user.username);
    request.input('email', sql.VarChar, user.email);
    request.input('passwordHash', sql.VarChar, user.passwordHash);
    
    const query = `
      INSERT INTO Users (username, email, password_hash, level, total_xp, current_streak) 
      OUTPUT INSERTED.id, INSERTED.username, INSERTED.email, INSERTED.level, INSERTED.total_xp, INSERTED.current_streak
      VALUES (@username, @email, @passwordHash, 1, 0, 0)
    `;
    
    const result = await request.query(query);
    const row = result.recordset[0];

    user.id = row.id;
    user.level = row.level;
    user.totalXp = row.total_xp;
    (user as any).currentStreak = row.current_streak; 

    return user;
  }

  // MÉTODO PARA TELEGRAM AÑADIDO AQUÍ
  async updateTelegramChatId(userId: number, telegramChatId: string): Promise<boolean> {
    const request = new sql.Request();
    request.input('userId', sql.Int, userId);
    request.input('telegramChatId', sql.VarChar, telegramChatId);

    const query = `
        UPDATE Users 
        SET telegram_chat_id = @telegramChatId 
        WHERE id = @userId
    `;

    const result = await request.query(query);
    return result.rowsAffected[0] > 0;
  }
}