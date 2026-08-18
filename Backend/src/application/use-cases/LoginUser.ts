import { UserRepository } from '../../domain/repositories/UserRepository';
import { User } from '../../domain/entities/User';
import bcrypt from 'bcrypt';

export class LoginUser {
  constructor(private userRepository: UserRepository) {}

  async execute(email: string, passwordPlain: string): Promise<User> {
    const user = await this.userRepository.findByEmail(email);
    if (!user) {
      throw new Error('Credenciales incorrectas');
    }

    const isPasswordValid = await bcrypt.compare(passwordPlain, user.passwordHash);
    if (!isPasswordValid) {
      throw new Error('Credenciales incorrectas');
    }

    return user;
  }
}