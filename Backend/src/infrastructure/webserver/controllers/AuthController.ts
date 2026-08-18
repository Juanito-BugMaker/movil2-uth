import { Request, Response } from 'express';
import { RegisterUser } from '../../../application/use-cases/RegisterUser';
import { LoginUser } from '../../../application/use-cases/LoginUser';
import { SQLUserRepository } from '../../repositories/SQLUserRepository'; // 👈 Importamos el repo
import nodemailer from 'nodemailer';

const transporter = nodemailer.createTransport({
  service: 'gmail',
  auth: {
    user: 'suazo0131994@gmail.com',
    pass: 'zxjbowbuvzyslytl' 
  }
});

export class AuthController {
  constructor(
    private registerUser: RegisterUser,
    private loginUser: LoginUser,
    private userRepository: SQLUserRepository // 👈 Inyectamos el repositorio aquí
  ) {}

  async register(req: Request, res: Response): Promise<void> {
    try {
      const { username, email, password } = req.body;
      const user = await this.registerUser.execute(username, email, password);
      
      res.status(201).json({ 
        id: user.id, 
        username: user.username, 
        email: user.email,
        level: user.level,
        totalXp: user.totalXp,
        currentStreak: (user as any).currentStreak || 0
      });
    } catch (error: any) {
      res.status(400).json({ error: error.message });
    }
  }

  async login(req: Request, res: Response): Promise<void> {
    try {
      const { email, password } = req.body;
      const user = await this.loginUser.execute(email, password);
      
      const mailOptions = {
        from: '"Seguridad Algoritmia" <tucorreo@gmail.com>',
        to: user.email,
        subject: '🔔 Nuevo inicio de sesión detectado',
        html: `
          <div style="font-family: Arial, sans-serif; padding: 20px; color: #333;">
            <h2 style="color: #A259FF;">¡Hola ${user.username}!</h2>
            <p>Hemos detectado un nuevo inicio de sesión en tu cuenta de <strong>Algoritmia</strong> desde un dispositivo iOS.</p>
            <p>Si fuiste tú, puedes ignorar este mensaje y seguir construyendo tu racha. 🔥</p>
            <br>
            <p style="font-size: 12px; color: #888;">Si no fuiste tú, por favor cambia tu contraseña inmediatamente.</p>
          </div>
        `
      };

      transporter.sendMail(mailOptions).catch(err => {
        console.error("❌ Error enviando correo de alerta:", err);
      });

      res.status(200).json({ 
        id: user.id, 
        username: user.username, 
        email: user.email, 
        level: user.level, 
        totalXp: user.totalXp,
        currentStreak: (user as any).currentStreak || 0
      });
    } catch (error: any) {
      res.status(401).json({ error: error.message });
    }
  }

  // 👈 NUEVO MÉTODO PARA ACTUALIZAR TELEGRAM ID
  async updateTelegramChatId(req: Request, res: Response): Promise<void> {
    try {
        const id = parseInt(req.params.id as string, 10);
        const { telegramChatId } = req.body;

        if (!telegramChatId) {
            res.status(400).json({ error: "El campo telegramChatId es requerido" });
            return;
        }

        const success = await this.userRepository.updateTelegramChatId(id, telegramChatId);

        if (success) {
            res.status(200).json({ message: "Telegram Chat ID actualizado correctamente" });
        } else {
            res.status(404).json({ error: "Usuario no encontrado" });
        }
    } catch (error: any) {
        console.error("❌ Error al actualizar Telegram ID:", error);
        res.status(500).json({ error: "Error interno del servidor" });
    }
  }
}