import { HabitLogRepository } from '../../domain/repositories/HabitLogRepository';

export class ToggleHabitLog {
  constructor(private habitLogRepository: HabitLogRepository) {}

  async execute(habitId: number, userId: number, logDate?: string) {
    const dateToLog = logDate || new Date().toISOString().split('T')[0];
    const result = await this.habitLogRepository.toggleCompletion(habitId, dateToLog);

    // Si el hábito se completó, actualizamos progreso y racha
    if (result.isCompleted && userId) {
      await this.habitLogRepository.updateUserProgress(userId); // 👈 NUEVO LLAMADO
    }

    return result;
  }
}