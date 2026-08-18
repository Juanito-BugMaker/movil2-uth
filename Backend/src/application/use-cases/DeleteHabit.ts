import { HabitRepository } from '../../domain/repositories/HabitRepository';

export class DeleteHabit {
  constructor(private habitRepository: HabitRepository) {}

  async execute(id: number): Promise<boolean> {
    const existingHabit = await this.habitRepository.findById(id);
    if (!existingHabit) {
      throw new Error('El hábito no existe');
    }

    return await this.habitRepository.delete(id);
  }
}