import { useParams } from 'react-router';
import { z } from 'zod';

const yearOfMonthSchema = z.object({
  year: z.coerce.number().int(),
  month: z.coerce.number().int().min(1).max(12),
});

export const useYearOfMonth = (): z.infer<typeof yearOfMonthSchema> | null => yearOfMonthSchema.safeParse(useParams()).data ?? null;
