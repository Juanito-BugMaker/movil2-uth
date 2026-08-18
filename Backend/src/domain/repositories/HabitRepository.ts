import { Habit } from '../entities/Habit';

export interface HabitRepository {
  save(habit: Habit): Promise<Habit>;
  findByUserId(userId: number): Promise<Habit[]>;
  findById(id: number): Promise<Habit | null>;
  update(habit: Habit): Promise<Habit>;
  delete(id: number): Promise<boolean>;
}