import { CategoryRepository } from '../../domain/repositories/CategoryRepository';

export class GetCategories {
  constructor(private categoryRepository: CategoryRepository) {}
  async execute() {
    return await this.categoryRepository.findAll();
  }
}