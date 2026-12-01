import React, { Suspense, useLayoutEffect } from 'react';
import { Link, NavigationType, useNavigationType } from 'react-router';
import { Card } from 'react-bootstrap';
import { PaginateProvider } from '../contexts/PaginateContext';
import { useFetchData } from '../hooks';
import { CreatedAt, EntryCategories, NotFound } from './ui';
import type { EntriesPageType } from '../types';

const LazyEntryListSkeleton = React.lazy(() => import('./EntryListSkeleton'));

type EntryListProps = {
  page: number
  fetcher: () => Promise<EntriesPageType>
  paginator?: React.ReactNode
};

const EntryList = ({ page, fetcher, paginator }: EntryListProps): React.JSX.Element => {
  const navigationType = useNavigationType();
  const { data, isError } = useFetchData(fetcher);

  useLayoutEffect(() => {
    if (data === null || navigationType === NavigationType.Pop) {
      return;
    }

    window.scrollTo(0, 0);
  }, [data, page, navigationType]);

  if (isError) {
    return <NotFound />;
  }

  if (data === null) {
    return (
      <Suspense fallback={<div>loading...</div>}>
        <LazyEntryListSkeleton />
      </Suspense>
    );
  }

  return (
    <PaginateProvider value={{ page, totalPages: data.total_pages }}>
      {data.entries.map((entry) => {
        return (
          <Card key={entry.id} className="position-relative rounded-4 mb-5 overflow-hidden" role="listitem" aria-label="entry">
            <Card.Header className="py-3">
              <CreatedAt date={entry.date} />
            </Card.Header>
            <Card.Img src={entry.cover} variant="top" className="object-fit-cover rounded-0" />
            <Card.Body>
              <Card.Title as="h3" className="mb-4">
                <Link to={entry.permalink} className="stretched-link fs-2 fw-bold">{entry.title}</Link>
              </Card.Title>
              <Card.Text>
                {entry.description}
              </Card.Text>
            </Card.Body>
            <Card.Footer className="position-relative mt-3">
              <EntryCategories taxonomies={entry.taxonomies} className="justify-content-end p-2 pe-0" />
            </Card.Footer>
          </Card>
        );
      })}
      {paginator}
    </PaginateProvider>
  );
};

export default EntryList;
