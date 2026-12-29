# Plugin: RecentEntries

Plugin that gets the latest entries. When enabled, data is available depending on `mode`

- html: template instance variable @recent_entries (array of entry links with id, title, permalink, cover)
- json: recent_entries.json (array of id, title, permalink, cover)

Entries with `index: false` are excluded

## Parameters

Parameters for the entries to get, defined in lib/simpress/plugin/recent_entries.rb

| Constant | Value | Description |
| -------- | ----- | ----------- |
| LIMIT | 5 | Maximum number of entries to get |

## React Example (json mode)

```tsx
// src/components/RecentEntries.tsx
import { Link } from 'react-router';
import { useQuery } from '@tanstack/react-query';
import type { EntryLinkType } from '../types';

const fetchData = async (): Promise<EntryLinkType[]> => {
  const res = await fetch('/recent_entries.json');

  if (!res.ok) {
    throw new Error('ERROR');
  }

  return await res.json() as EntryLinkType[];
};

const RecentEntries = (): React.JSX.Element | null => {
  const { data } = useQuery({ queryKey: ['recent'], queryFn: () => fetchData() });

  if (data === undefined) {
    return null;
  }

  return (
    <ul>
      {data.map((entry) => (
        <li key={entry.id}>
          <Link to={entry.permalink}>{entry.title}</Link>
        </li>
      ))}
    </ul>
  );
};

export default RecentEntries;
```
