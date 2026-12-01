import { useCallback } from 'react';
import Simpress from '../api/Simpress';
import { EntryList, Paginator } from '../components';
import { usePage } from '../hooks';

const EntryListPage = (): React.JSX.Element => {
  const page = usePage();
  const fetcher = useCallback(async () => {
    await new Promise((r) => setTimeout(r, 3000));
    return Simpress.getEntriesByPage(page);
  }, [page]);

  return <EntryList page={page} fetcher={fetcher} paginator={<Paginator basePath="/page" />} />;
};

export default EntryListPage;
