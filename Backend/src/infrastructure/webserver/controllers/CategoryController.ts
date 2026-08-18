import { Request, Response } from 'express';
import { GetCategories } from '../../../application/use-cases/GetCategories';

export class CategoryController {
  constructor(private getCategories: GetCategories) {}

  async getAll(req: Request, res: Response): Promise<void> {
    try {
      const categories = await this.getCategories.execute();
      res.status(200).json(categories);
    } catch (error: any) {
      res.status(400).json({ error: error.message });
    }
  }
}