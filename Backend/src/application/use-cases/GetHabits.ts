import { HabitRepository } from '../../domain/repositories/HabitRepository';
import { Habit } from '../../domain/entities/Habit';

export class GetHabits {
  constructor(private habitRepository: HabitRepository) {}

  async execute(userId: number): Promise<Habit[]> {
    return await this.habitRepository.findByUserId(userId);
  }
}