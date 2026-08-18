import { Request, Response } from 'express';
import { CreateHabit } from '../../../application/use-cases/CreateHabit';
import { GetHabits } from '../../../application/use-cases/GetHabits';
import { UpdateHabit } from '../../../application/use-cases/UpdateHabit';
import { DeleteHabit } from '../../../application/use-cases/DeleteHabit';
import { SQLUserRepository } from '../../repositories/SQLUserRepository'; // 👈 1. Importamos el repositorio de usuarios

export class HabitController {
  constructor(
    private createHabit: CreateHabit,
    private getHabits: GetHabits,
    private updateHabit: UpdateHabit,
    private deleteHabit: DeleteHabit,
    private userRepository: SQLUserRepository // 👈 2. Inyectamos el repositorio en el constructor
  ) {}

  async sendTestReminder(req: Request, res: Response): Promise<void> {
  try {
    const { userId } = req.body;

    const user = await this.userRepository.findById(userId);
    const telegramChatId = (user as any)?.telegramChatId || (user as any)?.telegram_chat_id;

    if (!telegramChatId) {
      res.status(400).json({ error: 'El usuario no tiene Telegram vinculado' });
      return;
    }

    // Le enviamos la señal a n8n
    await fetch('http://localhost:5678/webhook/test-reminder', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        chat_id: telegramChatId,
        username: user?.username || 'Usuario'
      })
    });

    res.status(200).json({ message: 'Recordatorio enviado a Telegram' });
  } catch (error: any) {
    res.status(500).json({ error: error.message });
  }
}

  async create(req: Request, res: Response): Promise<void> {
    try {
      // 1. Ejecutamos el caso de uso para crear el hábito
      const habit = await this.createHabit.execute(req.body);

      // 2. ⚡ FASE 2: Disparamos la notificación a n8n sin detener la respuesta
      if (habit && habit.userId) {
        this.sendWebhookToN8n(habit.userId, habit.name, habit.frequency);
      }

      // 3. Respondemos al cliente inmediatamente
      res.status(201).json(habit);
    } catch (error: any) {
      res.status(400).json({ error: error.message });
    }
  }

  async getByUser(req: Request, res: Response): Promise<void> {
    try {
      const userId = parseInt(req.params.userId as string, 10);
      const habits = await this.getHabits.execute(userId);
      res.status(200).json(habits);
    } catch (error: any) {
      res.status(400).json({ error: error.message });
    }
  }

  async update(req: Request, res: Response): Promise<void> {
    try {
      const id = parseInt(req.params.id as string, 10);
      const updated = await this.updateHabit.execute(id, req.body);
      res.status(200).json(updated);
    } catch (error: any) {
      res.status(400).json({ error: error.message });
    }
  }

  async delete(req: Request, res: Response): Promise<void> {
    try {
      const id = parseInt(req.params.id as string, 10);
      await this.deleteHabit.execute(id);
      res.status(200).json({ message: 'Hábito eliminado correctamente' });
    } catch (error: any) {
      res.status(400).json({ error: error.message });
    }
  }

  // 🤖 3. Método auxiliar para comunicarse con n8n
  private async sendWebhookToN8n(userId: number, habitName: string, frequency: string): Promise<void> {
    try {
      // Consultamos el usuario para obtener su ID de Telegram
      const user = await this.userRepository.findById(userId);
      const telegramChatId = (user as any)?.telegramChatId || (user as any)?.telegram_chat_id;

      if (user && telegramChatId) {
        // Usa '/webhook-test/habit-created' mientras estés probando en n8n
        // Cámbialo a '/webhook/habit-created' al activar el flujo definitivamente
        await fetch('http://localhost:5678/webhook/habit-created', {
          method: 'POST',
          headers: { 'Content-Type': 'application/json' },
          body: JSON.stringify({
            chat_id: telegramChatId,
            habitName: habitName,
            frequency: frequency
          })
        });
        console.log("🚀 Webhook de hábito enviado a n8n con éxito.");
      }
    } catch (error) {
      // Manejo silencioso de errores para evitar afectar el uso normal de la app
      console.log("⚠️ No se pudo enviar el webhook a n8n:", error);
    }
  }
}