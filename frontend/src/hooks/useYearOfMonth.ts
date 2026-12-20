import { useParams } from 'react-router';
import { z } from 'zod';

const yearOfMonthSchema = z.object({
  year: z.coerce.number().int(),
  month: z.coerce.number().int().min(1).max(12),
});

export const useYearOfMonth = (): { year: number | null, month: number | null } => {
  const result = yearOfMonthSchema.safeParse(useParams());
  return result.success ? result.data : { year: null, month: null };
};
