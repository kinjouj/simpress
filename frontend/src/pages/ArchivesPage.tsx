import { useQuery } from '@tanstack/react-query';
import Simpress from '../api/Simpress';
import { EntryList, Paginator } from '../components/entry';
import { NotFound } from '../components/ui';
import { usePage, useYearOfMonth } from '../hooks';

const ArchivesEntryList = ({ year, month }: { year: number, month: number }): React.JSX.Element => {
  const page = usePage();
  const { data, isError } = useQuery({
    queryKey: ['archives', year, month, page],
    queryFn: async () => {
      await new Promise((r) => setTimeout(r, 3000));
      return Simpress.getEntriesByArchive(year, month, page);
    },
  });

  return (
    <EntryList
      page={page}
      data={data}
      isError={isError}
      paginator={<Paginator prefix={`/archives/${year}/${String(month).padStart(2, '0')}`} />}
    />
  );
};

const ArchivesPage = (): React.JSX.Element => {
  const yearOfMonth = useYearOfMonth();

  if (yearOfMonth === null) {
    return <NotFound />;
  }

  return <ArchivesEntryList year={yearOfMonth.year} month={yearOfMonth.month} />;
};

export default ArchivesPage;
