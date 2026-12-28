import { act, render, screen } from '@testing-library/react';
import { MemoryRouter, Outlet, Route, Routes } from 'react-router';
import Prism from 'prismjs';
import EntryPage from '../../src/pages/EntryPage';
import Simpress from '../../src/api/Simpress';
import { testEntryData } from '../fixtures/testEntryData';
import { QueryWrapper } from '../helpers/QueryWrapper';
import type { RenderResult } from '@testing-library/react';

vi.mock('../../src/api/Simpress');
const SimpressMock = vi.mocked(Simpress);

const renderEntryPage = (setToc = vi.fn()): RenderResult => {
  return render(
    <QueryWrapper>
      <MemoryRouter initialEntries={['/test.html']}>
        <Routes>
          <Route element={<Outlet context={setToc} />}>
            <Route path="/*" element={<EntryPage />} />
          </Route>
        </Routes>
      </MemoryRouter>
    </QueryWrapper>
  );
};

describe('EntryPage', () => {
  beforeEach(() => {
    vi.useFakeTimers({ shouldAdvanceTime: true });
    vi.spyOn(Prism, 'highlightAll').mockImplementation(() => {});
  });

  afterEach(() => {
    vi.useRealTimers();
  });

  it('shows the entry', async () => {
    SimpressMock.getEntry.mockResolvedValue(testEntryData);
    renderEntryPage();
    act(() => {
      vi.runAllTimers();
    });

    const title = await screen.findByRole('heading', { level: 1, name: 'test1' });
    expect(title).toBeInTheDocument();
    expect(SimpressMock.getEntry).toHaveBeenCalledWith('/test.json');
  });

  it('passes the table of contents until unmounted', async () => {
    SimpressMock.getEntry.mockResolvedValue(testEntryData);
    const setToc = vi.fn();
    const { unmount } = renderEntryPage(setToc);
    act(() => {
      vi.runAllTimers();
    });

    await screen.findByRole('heading', { level: 1, name: 'test1' });
    expect(setToc).toHaveBeenLastCalledWith(testEntryData.toc);

    unmount();

    expect(setToc).toHaveBeenLastCalledWith(undefined);
  });

  it('shows the adjacent entries', async () => {
    const prev = { id: '4', title: 'older', permalink: '/older.html', cover: '/images/no_image.webp' };
    SimpressMock.getEntry.mockResolvedValue({ ...testEntryData, prev });
    renderEntryPage();
    act(() => {
      vi.runAllTimers();
    });

    expect(await screen.findByRole('link', { name: /older/ })).toHaveAttribute('href', '/older.html');
  });

  it('shows Not Found if null', async () => {
    render(
      <QueryWrapper>
        <MemoryRouter>
          <EntryPage />
        </MemoryRouter>
      </QueryWrapper>
    );

    expect(await screen.findByText('Not Found')).toBeInTheDocument();
  });

  it('shows Not Found on error', async () => {
    SimpressMock.getEntry.mockRejectedValue(new Error('ERROR'));
    renderEntryPage();
    act(() => {
      vi.runAllTimers();
    });

    expect(await screen.findByText('Not Found')).toBeInTheDocument();
  });
});
