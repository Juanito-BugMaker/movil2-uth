import { HabitLogRepository } from '../../domain/repositories/HabitLogRepository';

export class GetHabitHistory {
  constructor(private habitLogRepository: HabitLogRepository) {}

  async execute(habitId: number) {
    return await this.habitLogRepository.findByHabitId(habitId);
  }
}