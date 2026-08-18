import { HabitRepository } from '../../domain/repositories/HabitRepository';
import { Habit } from '../../domain/entities/Habit';

export class UpdateHabit {
  constructor(private habitRepository: HabitRepository) {}

  async execute(id: number, data: any): Promise<Habit> {
    const existingHabit = await this.habitRepository.findById(id);
    if (!existingHabit) {
      throw new Error('El hábito no existe');
    }

    const updatedHabit = new Habit(
      id,
      existingHabit.userId,
      data.categoryId ?? existingHabit.categoryId,
      data.name ?? existingHabit.name,
      data.icon ?? existingHabit.icon,
      data.colorHex ?? existingHabit.colorHex,
      data.frequency ?? existingHabit.frequency,
      data.reminderTime ?? existingHabit.reminderTime,
      existingHabit.createdAt
    );

    return await this.habitRepository.update(updatedHabit);
  }
}