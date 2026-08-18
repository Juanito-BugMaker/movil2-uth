export class Habit {
  constructor(
    public id: number | null,
    public userId: number,
    public categoryId: number,
    public name: string,
    public icon: string,
    public colorHex: string,
    public frequency: string, // En TS lo manejamos como string (Diario, Semanal, etc.)
    public reminderTime?: string,
    public createdAt?: Date,
    public customDays?: string
  ) {}
}