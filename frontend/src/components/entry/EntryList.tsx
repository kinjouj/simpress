import { Link } from 'react-router';
import { Card } from 'react-bootstrap';
import { PaginateProvider } from '../../contexts/PaginateContext';
import { useScrollToTop } from '../../hooks';
import { NotFound } from '../ui';
import EntryListSkeleton from './EntryListSkeleton';
import CreatedAt from './CreatedAt';
import EntryCategories from './EntryCategories';
import type { EntriesPageType } from '../../types';

type EntryListProps = {
  page: number
  data?: EntriesPageType
  isError: boolean
  paginator?: React.ReactNode
};

const EntryList = ({ page, data, isError, paginator }: EntryListProps): React.JSX.Element => {
  useScrollToTop(data !== undefined);

  if (isError) {
    return <NotFound />;
  }

  if (data === undefined) {
    return <EntryListSkeleton />;
  }

  return (
    <PaginateProvider value={{ page, totalPages: data.total_pages }}>
      <div role="list">
        {data.entries.map((entry) => {
          return (
            <Card key={entry.id} className="position-relative rounded-4 mb-5 overflow-hidden" role="listitem" aria-label="entry">
              <Card.Header className="py-3">
                <CreatedAt date={entry.date} />
              </Card.Header>
              <Card.Img src={entry.cover} alt="" className="object-fit-cover rounded-0" variant="top" />
              <Card.Body>
                <Card.Title as="h3" className="mb-4">
                  <Link to={entry.permalink} className="stretched-link fs-2 fw-bold">{entry.title}</Link>
                </Card.Title>
                <Card.Text>
                  {entry.description}
                </Card.Text>
              </Card.Body>
              <Card.Footer className="mt-3">
                <EntryCategories taxonomies={entry.taxonomies} className="justify-content-end p-2 pe-0" />
              </Card.Footer>
            </Card>
          );
        })}
      </div>
      {paginator}
    </PaginateProvider>
  );
};

export default EntryList;
