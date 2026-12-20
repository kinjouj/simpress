import { useParams } from 'react-router';
import { z } from 'zod';

const pageSchema = z.coerce.number().int().min(1).catch(1);
export const usePage = (): number => pageSchema.parse(useParams().page);
