export class HabitLog {
  constructor(
    public id: number | null,
    public habitId: number,
    public logDate: string, // Formato YYYY-MM-DD
    public isCompleted: boolean = true
  ) {}
}