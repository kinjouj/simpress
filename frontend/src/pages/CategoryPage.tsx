import { useQuery } from '@tanstack/react-query';
import Simpress from '../api/Simpress';
import { EntryList, Paginator } from '../components/entry';
import { NotFound } from '../components/ui';
import { useCategory, usePage } from '../hooks';

const CategoryEntryList = ({ category }: { category: string }): React.JSX.Element => {
  const page = usePage();
  const { data, isError } = useQuery({
    queryKey: ['categories', category, page],
    queryFn: async () => {
      await new Promise((r) => setTimeout(r, 3000));
      return Simpress.getEntriesByCategory(category, page);
    },
  });

  return (
    <EntryList
      page={page}
      data={data}
      isError={isError}
      paginator={<Paginator prefix={`/archives/categories/${category}`} />}
    />
  );
};

const CategoryPage = (): React.JSX.Element => {
  const category = useCategory();

  if (category === null) {
    return <NotFound />;
  }

  return <CategoryEntryList category={category} />;
};

export default CategoryPage;
