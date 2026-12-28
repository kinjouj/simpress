import { render, screen } from '@testing-library/react';
import { MemoryRouter, Route, Routes } from 'react-router';
import EntryList from '../../../src/components/entry/EntryList';
import Paginator from '../../../src/components/entry/Paginator';
import { testEntryData } from '../../fixtures/testEntryData';
import type { EntriesPageType } from '../../../src/types';

const renderEntryList = (data?: EntriesPageType, isError = false, paginator?: React.ReactNode): void => {
  render(
    <MemoryRouter>
      <Routes>
        <Route
          path="*"
          element={<EntryList page={1} data={data} isError={isError} paginator={paginator} />}
        />
      </Routes>
    </MemoryRouter>
  );
};

describe('EntryList', () => {
  it('shows loading without data', () => {
    renderEntryList();

    expect(screen.getAllByRole('listitem', { name: 'entry-skeleton' })).toHaveLength(5);
  });

  it('shows the entries', () => {
    renderEntryList({ entries: [testEntryData], total_pages: 1 });

    expect(screen.getAllByRole('listitem', { name: 'entry' })).toHaveLength(1);
  });

  it('shows the paginator', () => {
    renderEntryList({ entries: [testEntryData], total_pages: 2 }, false, <Paginator prefix="/page" />);

    expect(screen.getByRole('link', { name: 'Next' })).toHaveAttribute('href', '/page/2');
  });

  it('shows Not Found on error', () => {
    renderEntryList(undefined, true);

    expect(screen.getByText('Not Found')).toBeInTheDocument();
  });
});
