import { HabitLog } from '../entities/HabitLog';

export interface HabitLogRepository {
  findByHabitAndDate(habitId: number, logDate: string): Promise<HabitLog | null>;
  save(habitLog: HabitLog): Promise<HabitLog>;
  toggleCompletion(habitId: number, logDate: string): Promise<{ log: HabitLog; isCompleted: boolean }>;
  findByHabitId(habitId: number): Promise<HabitLog[]>;
  
  //Reemplazamos la función vieja por la nueva:
  updateUserProgress(userId: number): Promise<void>;
}