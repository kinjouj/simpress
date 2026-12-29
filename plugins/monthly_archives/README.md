# Plugin: MonthlyArchives

Plugin that counts entries by month. Outputs HTML or JSON depending on mode

- html: template instance variable @monthly_archives_content (String, the rendered monthly_archives.erb)
- json: monthly_archives.json (object of year, month and count)

Entries with index: false are excluded

## monthly_archives.erb

@archives is a hash of year => { month => count }. Years are in descending order, months in ascending order

Example

```erb
<div class="monthly-archives">
  <% @archives.each do |year, months| %>
  <details>
    <summary><%== year %></summary>
    <ul class="ms-3">
      <% months.each do |month, count| %>
      <% mm = month.to_s.rjust(2, "0") %>
      <li><a href="/archives/<%== year %>/<%== mm %>"><%== month %> (<%== count %>)</a></li>
      <% end %>
    </ul>
  </details>
  <% end %>
</div>
```

## React Example (json mode)

```tsx
// src/components/MonthlyArchives.tsx
import { Link } from 'react-router';
import { useQuery } from '@tanstack/react-query';

type MonthlyArchivesType = Record<string, Record<string, number>>;

const fetchData = async (): Promise<MonthlyArchivesType> => {
  const res = await fetch('/monthly_archives.json');

  if (!res.ok) {
    throw new Error('ERROR');
  }

  return await res.json() as MonthlyArchivesType;
};

const MonthlyArchives = (): React.JSX.Element | null => {
  const { data } = useQuery({ queryKey: ['monthlyArchives'], queryFn: () => fetchData() });

  if (data === undefined) {
    return null;
  }

  return (
    <>
      {Object.entries(data).reverse().map(([year, months]) => (
        <details key={year}>
          <summary>{year}</summary>
          <ul>
            {Object.entries(months).map(([month, count]) => (
              <li key={month}>
                <Link to={`/archives/${year}/${month.padStart(2, '0')}`}>{month} ({count})</Link>
              </li>
            ))}
          </ul>
        </details>
      ))}
    </>
  );
};

export default MonthlyArchives;
```
