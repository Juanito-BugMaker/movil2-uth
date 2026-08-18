import { HabitRepository } from '../../domain/repositories/HabitRepository';
import { Habit } from '../../domain/entities/Habit';

export class CreateHabit {
  constructor(private habitRepository: HabitRepository) { }

  async execute(data: any): Promise<Habit> {
    // Aquí podrías agregar validaciones (ej. que el nombre no esté vacío)
    const newHabit = new Habit(
      null,
      data.userId,
      data.categoryId,
      data.name,
      data.icon,
      data.colorHex,
      data.frequency,
      data.reminderTime,
      undefined, // Esto es el createdAt (que la BD genera solo)
      data.customDays // 👈 ¡AQUÍ ESTÁ EL FIX!
    );

    return await this.habitRepository.save(newHabit);
  }
}