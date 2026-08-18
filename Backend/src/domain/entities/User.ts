export class User {
  constructor(
    public id: number | null,
    public username: string,
    public email: string,
    public passwordHash: string,
    public level: number = 1,
    public totalXp: number = 0,
    public createdAt?: Date,
    public currentStreak: number = 0, // NUEVO CAMPO
    public lastLogDate?: Date         // NUEVO CAMPO
  ) {}
}