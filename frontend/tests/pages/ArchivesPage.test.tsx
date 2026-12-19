import { act, render, screen } from '@testing-library/react';
import { MemoryRouter, Route, Routes } from 'react-router';
import ArchivesPage from '../../src/pages/ArchivesPage';
import Simpress from '../../src/api/Simpress';
import { testEntryData } from '../fixtures/testEntryData';
import { QueryWrapper } from '../helpers/QueryWrapper';
import type { RenderResult } from '@testing-library/react';

vi.mock('../../src/api/Simpress');
const SimpressMock = vi.mocked(Simpress);

const renderArchives = (): RenderResult => {
  return render(
    <QueryWrapper>
      <MemoryRouter initialEntries={['/archives/1234/01/1']}>
        <Routes>
          <Route path="/archives/:year/:month/:page" element={<ArchivesPage />} />
        </Routes>
      </MemoryRouter>
    </QueryWrapper>
  );
};

describe('ArchivesPage', () => {
  beforeEach(() => {
    vi.useFakeTimers({ shouldAdvanceTime: true });
  });

  afterEach(() => {
    vi.useRealTimers();
  });

  it('shows archive entries', async () => {
    SimpressMock.getEntriesByArchive.mockResolvedValue({ entries: [testEntryData], total_pages: 2 });
    renderArchives();
    act(() => {
      vi.runAllTimers();
    });

    const entries = await screen.findAllByRole('listitem', { name: 'entry' });
    expect(entries).toHaveLength(1);
    expect(SimpressMock.getEntriesByArchive).toHaveBeenCalledWith(1234, 1, 1);
    expect(screen.getByRole('link', { name: 'Next' })).toHaveAttribute('href', '/archives/1234/01/2');
  });

  it('shows Not Found if null', async () => {
    render(
      <QueryWrapper>
        <MemoryRouter>
          <ArchivesPage />
        </MemoryRouter>
      </QueryWrapper>
    );

    expect(await screen.findByText('Not Found')).toBeInTheDocument();
  });

  it('shows Not Found on error', async () => {
    SimpressMock.getEntriesByArchive.mockRejectedValue(new Error('ERROR'));
    renderArchives();
    act(() => {
      vi.runAllTimers();
    });

    expect(await screen.findByText('Not Found')).toBeInTheDocument();
  });
});
