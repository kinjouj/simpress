import { useQuery } from '@tanstack/react-query';
import Simpress from '../api/Simpress';
import { EntryList, Paginator } from '../components/entry';
import { usePage } from '../hooks';

const EntryListPage = (): React.JSX.Element => {
  const page = usePage();
  const { data, isError } = useQuery({
    queryKey: ['entries', page],
    queryFn: async () => {
      await new Promise((r) => setTimeout(r, 3000));
      return Simpress.getEntriesByPage(page);
    },
  });

  return <EntryList page={page} data={data} isError={isError} paginator={<Paginator prefix="/page" />} />;
};

export default EntryListPage;
