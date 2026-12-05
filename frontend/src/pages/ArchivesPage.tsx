import { useCallback } from 'react';
import Simpress from '../api/Simpress';
import { EntryList, NotFound, Paginator } from '../components';
import { usePage, useYearOfMonth } from '../hooks';

const ArchivesEntryList = ({ year, month }: { year: number, month: number }): React.JSX.Element => {
  const page = usePage();
  const fetcher = useCallback(async () => {
    await new Promise((r) => setTimeout(r, 3000));
    return Simpress.getEntriesByArchive(year, month, page);
  }, [year, month, page]);

  return (
    <EntryList
      page={page}
      fetcher={fetcher}
      paginator={<Paginator basePath={`/archives/${year}/${String(month).padStart(2, '0')}`} />}
    />
  );
};

const ArchivesPage = (): React.JSX.Element => {
  const { year, month } = useYearOfMonth();

  if (year === null || month === null) {
    return <NotFound />;
  }

  return <ArchivesEntryList year={year} month={month} />;
};

export default ArchivesPage;
