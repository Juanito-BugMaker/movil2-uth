import sql from 'mssql';
import { Category } from '../../domain/entities/Category';
import { CategoryRepository } from '../../domain/repositories/CategoryRepository';

export class SQLCategoryRepository implements CategoryRepository {
  async findAll(): Promise<Category[]> {
    const result = await sql.query('SELECT * FROM Categories');
    return result.recordset.map(row => new Category(row.id, row.name));
  }
}