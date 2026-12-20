import { Link } from 'react-router';
import { Stack } from 'react-bootstrap';
import { useQuery } from '@tanstack/react-query';
import Simpress from '../api/Simpress';

const RecentEntries = (): React.JSX.Element => {
  const { data, isPending, isError } = useQuery({ queryKey: ['recent'], queryFn: () => Simpress.getRecentEntries() });

  if (isError) {
    return (<div>Error</div>);
  }

  if (isPending) {
    return (<div>loading...</div>);
  }

  return (
    <Stack className="mb-3" role="list">
      {data.map((entry) => (
        <div key={entry.id} role="listitem">
          <Link to={entry.permalink}>{entry.title}</Link>
        </div>
      ))}
    </Stack>
  );
};

export default RecentEntries;
