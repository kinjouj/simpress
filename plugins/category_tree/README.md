# Plugin: CategoryTree

Plugin that processes and outputs the category list. Converts a flat category structure to a nested one and outputs HTML or JSON

## Overview

1. If `category_indexes.json` exists, moves child categories under their parents as defined there and removes them from the root level
1. If `orders` is defined in `category_indexes.json`, sorts the categories by it
1. Outputs sidebar HTML or `categories.json` depending on `mode`

## Requirements

`categories` must be listed in `types` of taxonomies.yaml

## Output

- html: template instance variable @sidebar_categories_content (String, the rendered sidebar_categories.erb)
- json: categories.json (array of key, name, count, children)

## category_indexes.json

Optional file that defines parent-child relations. Categories are nested only when this file exists

```json
{
  "parent category key": ["child category key 1", "child category key 2"],
  "tech": ["ruby", "python"],
  "orders": ["tech", "life"]
}
```

- Defined children move into the parent's `children` and are removed from the root level
- Keys that don't exist are skipped
- `orders` is an optional list of category keys that sets the display order. It applies to the root level and to each `children` list. Categories not listed come after the listed ones, in their original order. `orders` itself isn't treated as a category

### sidebar_categories.erb

```erb
<% @categories.each do |value| %>
<div>
  <a href="/archives/categories/<%== value.key %>"><%= value.name %> (<%== value.count %>)</a>
  <% if value.children.count > 0 %>
  <div>
    <%== render_partial("sidebar_categories", categories: value.children) %>
  </div>
  <% end %>
</div>
<% end %>
```

- `@categories` is already in the order of `orders`. Sorting it in the template discards that order
- `render_partial` is provided by the theme_helper plugin. Add theme_helper to plugins in config.yaml

## React Example (json mode)

```tsx
// src/components/Categories.tsx
import { Link } from 'react-router';
import { useQuery } from '@tanstack/react-query';

type CategoryType = {
  key: string
  name: string
  count: number
  children: CategoryType[]
};

const fetchData = async (): Promise<CategoryType[]> => {
  const res = await fetch('/categories.json');

  if (!res.ok) {
    throw new Error('ERROR');
  }

  return await res.json() as CategoryType[];
};

const CategoryList = ({ categories }: { categories: CategoryType[] }): React.JSX.Element => {
  return (
    <ul>
      {categories.map((category) => (
        <li key={category.key}>
          <Link to={`/archives/categories/${category.key}`}>{category.name} ({category.count})</Link>
          {category.children.length > 0 && <CategoryList categories={category.children} />}
        </li>
      ))}
    </ul>
  );
};

const Categories = (): React.JSX.Element | null => {
  const { data } = useQuery({ queryKey: ['categoryTree'], queryFn: () => fetchData() });

  if (data === undefined) {
    return null;
  }

  return <CategoryList categories={data} />;
};

export default Categories;
```
