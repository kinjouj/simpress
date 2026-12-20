import { useEffect } from 'react';
import { useLocation } from 'react-router';
import { useQuery } from '@tanstack/react-query';
import Prism from 'prismjs';
import Simpress from '../api/Simpress';
import EntryPageSkeleton from '../components/EntryPageSkeleton';
import { AdjacentEntries, CreatedAt, NotFound, EntryCategories, RelatedEntries, TableOfContents } from '../components';
import { usePermalink, useScrollToTop } from '../hooks';

import 'prismjs/themes/prism-tomorrow.css';
import 'prismjs/plugins/autoloader/prism-autoloader';
import 'prismjs/plugins/line-numbers/prism-line-numbers';
import 'prismjs/plugins/line-numbers/prism-line-numbers.css';

Prism.plugins.autoloader.languages_path = 'https://cdnjs.cloudflare.com/ajax/libs/prism/1.30.0/components/'; // eslint-disable-line @typescript-eslint/no-unsafe-member-access

const EntryContent = ({ permalink }: { permalink: string }): React.JSX.Element => {
  const location = useLocation();
  const { data: entry, isError } = useQuery({
    queryKey: ['entry', permalink],
    queryFn: async () => {
      await new Promise((r) => setTimeout(r, 3000));
      return Simpress.getEntry(permalink);
    },
  });

  useScrollToTop(entry !== undefined);

  useEffect(() => {
    if (entry === undefined) {
      return;
    }

    requestAnimationFrame(() => {
      Prism.highlightAll();
    });
  }, [entry, location.key]);

  if (isError) {
    return <NotFound />;
  }

  if (entry === undefined) {
    return <EntryPageSkeleton />;
  }

  return (
    <article className="entry">
      <div className="entry-date fs-4 fw-bold my-2">
        <CreatedAt date={entry.date} />
      </div>
      <h1 className="entry-title fs-3 fw-bold my-3">{entry.title}</h1>
      <hr />
      <EntryCategories taxonomies={entry.taxonomies} className="entry-categories position-relative m-0" />
      <div dangerouslySetInnerHTML={{ __html: entry.content }} className="entry-content fs-6 my-4 mw-100" />
      <TableOfContents toc={entry.toc} />
      {(!!entry.prev || !!entry.next) && <AdjacentEntries next={entry.next} prev={entry.prev} />}
      {!!entry.similarities && entry.similarities.length > 0 && <RelatedEntries similarities={entry.similarities} />}
      <div style={{ marginTop: '30px' }}>
        <pre className="line-numbers"><code className="language-json">{JSON.stringify(entry, null, 2)}</code></pre>
      </div>
    </article>
  );
};

const EntryPage = (): React.JSX.Element => {
  const permalink = usePermalink();

  if (permalink === null) {
    return <NotFound />;
  }

  return <EntryContent permalink={permalink} />;
};

export default EntryPage;
