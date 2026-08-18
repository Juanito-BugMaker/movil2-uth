import { UserRepository } from '../../domain/repositories/UserRepository';
import { User } from '../../domain/entities/User';
import bcrypt from 'bcrypt';

export class RegisterUser {
  constructor(private userRepository: UserRepository) {}

  async execute(username: string, email: string, passwordPlain: string): Promise<User> {
    const existingUser = await this.userRepository.findByEmail(email);
    if (existingUser) {
      throw new Error('El correo ya está registrado');
    }

    const salt = await bcrypt.genSalt(10);
    const passwordHash = await bcrypt.hash(passwordPlain, salt);

    const newUser = new User(null, username, email, passwordHash);
    return await this.userRepository.save(newUser);
  }
}