import { Request, Response } from 'express';
import { ToggleHabitLog } from '../../../application/use-cases/ToggleHabitLog';
import { GetHabitHistory } from '../../../application/use-cases/GetHabitHistory';

export class HabitLogController {
  constructor(
    private toggleHabitLog: ToggleHabitLog,
    private getHabitHistory: GetHabitHistory
  ) {}

  async toggle(req: Request, res: Response): Promise<void> {
    try {
      const { habitId, userId, logDate } = req.body;
      if (!habitId) {
        res.status(400).json({ error: 'El habitId es obligatorio' });
        return;
      }

      const result = await this.toggleHabitLog.execute(
        parseInt(habitId, 10),
        userId ? parseInt(userId, 10) : 0,
        logDate
      );

      res.status(200).json(result);
    } catch (error: any) {
      res.status(400).json({ error: error.message });
    }
  }

  async getHistory(req: Request, res: Response): Promise<void> {
    try {
      const habitId = parseInt(req.params.habitId as string, 10);
      const history = await this.getHabitHistory.execute(habitId);
      res.status(200).json(history);
    } catch (error: any) {
      res.status(400).json({ error: error.message });
    }
  }
}