import { fireEvent, render, screen } from '@testing-library/react';
import { Link, MemoryRouter, Route, Routes } from 'react-router';
import EntryList from '../../src/components/EntryList';
import Paginator from '../../src/components/ui/Paginator';
import { testEntryData } from '../fixtures/testEntryData';
import type { MockInstance } from 'vitest';
import type { EntriesPageType } from '../../src/types';

const renderEntryList = (fetcher: () => Promise<EntriesPageType>, paginator?: React.ReactNode): void => {
  render(
    <MemoryRouter>
      <Routes>
        <Route
          path="*"
          element={(
            <>
              <Link to="/next">navigate</Link>
              <EntryList page={1} fetcher={fetcher} paginator={paginator} />
            </>
          )}
        />
      </Routes>
    </MemoryRouter>
  );
};

describe('EntryList', () => {
  let scrollTo: MockInstance<typeof window.scrollTo>;

  beforeEach(() => {
    scrollTo = vi.spyOn(window, 'scrollTo').mockImplementation(() => {});
  });

  it('shows loading while fetching', () => {
    renderEntryList(() => new Promise(() => {}));

    expect(screen.getByText('loading...')).toBeInTheDocument();
  });

  it('shows the entries', async () => {
    renderEntryList(() => Promise.resolve({ entries: [testEntryData], total_pages: 1 }));

    const entries = await screen.findAllByRole('listitem', { name: 'entry' });
    expect(entries).toHaveLength(1);
  });

  it('shows the paginator', async () => {
    renderEntryList(
      () => Promise.resolve({ entries: [testEntryData], total_pages: 2 }),
      <Paginator basePath="/page" />
    );

    expect(await screen.findByRole('link', { name: 'Next' })).toHaveAttribute('href', '/page/2');
  });

  it('shows Not Found on error', async () => {
    renderEntryList(() => Promise.reject(new Error('ERROR')));

    expect(await screen.findByText('Not Found')).toBeInTheDocument();
  });

  it('does not scroll on the initial POP navigation', async () => {
    renderEntryList(() => Promise.resolve({ entries: [testEntryData], total_pages: 1 }));
    await screen.findAllByRole('listitem', { name: 'entry' });

    expect(scrollTo).not.toHaveBeenCalled();
  });

  it('scrolls to the top on PUSH navigation', async () => {
    renderEntryList(() => Promise.resolve({ entries: [testEntryData], total_pages: 1 }));
    await screen.findAllByRole('listitem', { name: 'entry' });
    fireEvent.click(screen.getByText('navigate'));

    expect(scrollTo).toHaveBeenCalledWith(0, 0);
  });
});
