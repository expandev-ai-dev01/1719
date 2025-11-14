import { z } from 'zod';

const parseJson = (jsonString: unknown) => {
  if (typeof jsonString !== 'string') return undefined;
  try {
    return JSON.parse(jsonString);
  } catch {
    return undefined;
  }
};

const filtersSchema = z
  .object({
    categories: z.array(z.number().int()).optional(),
    flavors: z.array(z.number().int()).optional(),
    sizes: z.array(z.number().int()).optional(),
    bakers: z.array(z.number().int()).optional(),
    priceMin: z.number().min(0).optional(),
    priceMax: z.number().min(0).optional(),
    availability: z.enum(['disponivel', 'indisponivel', 'todos']).optional(),
  })
  .optional();

export const productListSchema = z.object({
  page: z.coerce.number().int().min(1).default(1),
  pageSize: z.coerce.number().int().min(1).max(36).default(12),
  orderBy: z
    .enum([
      'relevancia',
      'preco_menor',
      'preco_maior',
      'mais_vendidos',
      'melhor_avaliados',
      'mais_recentes',
    ])
    .default('relevancia'),
  searchTerm: z.string().max(100).optional(),
  filters: z.preprocess(parseJson, filtersSchema),
});
