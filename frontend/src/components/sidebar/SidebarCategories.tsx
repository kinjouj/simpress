import { Stack } from 'react-bootstrap';
import { Link } from 'react-router';
import { useQuery } from '@tanstack/react-query';
import Simpress from '../../api/Simpress';
import type { CategoryNodeType } from '../../types';

const SidebarCategoriesContent = ({ categories }: { categories: CategoryNodeType[] }): React.JSX.Element => {
  return (
    <Stack gap={1}>
      {categories.map((category) => (
        <div key={category.key}>
          <Link to={`/archives/categories/${category.key}`}>{category.name} ({category.count})</Link>
          {category.children.length > 0 && (
            <Stack className="ms-3">
              <SidebarCategoriesContent categories={category.children} />
            </Stack>
          )}
        </div>
      ))}
    </Stack>
  );
};

const SidebarCategories = (): React.JSX.Element => {
  const { data, isPending, isError } = useQuery({ queryKey: ['categories'], queryFn: () => Simpress.getCategories() });

  if (isError) {
    return <div>Error</div>;
  }

  if (isPending) {
    return <div>loading...</div>;
  }

  return (
    <SidebarCategoriesContent categories={data} />
  );
};

export default SidebarCategories;
