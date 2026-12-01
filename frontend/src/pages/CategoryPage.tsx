import { useCallback } from 'react';
import Simpress from '../api/Simpress';
import { EntryList, NotFound, Paginator } from '../components';
import { useCategory, usePage } from '../hooks';

const CategoryEntryList = ({ category }: { category: string }): React.JSX.Element => {
  const page = usePage();
  const fetcher = useCallback(async () => {
    await new Promise((r) => setTimeout(r, 3000));
    return Simpress.getEntriesByCategory(category, page);
  }, [category, page]);

  return (
    <EntryList
      page={page}
      fetcher={fetcher}
      paginator={<Paginator basePath={`/archives/categories/${category}`} />}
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
