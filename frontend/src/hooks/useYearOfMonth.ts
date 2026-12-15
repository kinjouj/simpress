import { useParams } from 'react-router';

export const useYearOfMonth = (): { year: number | null, month: number | null } => {
  const { year, month } = useParams();
  const parsedYear = parseInt(year ?? '', 10);
  const parsedMonth = parseInt(month ?? '', 10);

  if (Number.isNaN(parsedYear) || Number.isNaN(parsedMonth) || parsedMonth < 1 || parsedMonth > 12) {
    return { year: null, month: null };
  }

  return { year: parsedYear, month: parsedMonth };
};
