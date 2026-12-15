import { act, fireEvent, render, screen } from '@testing-library/react';
import { MemoryRouter, Route, Routes } from 'react-router';
import Prism from 'prismjs';
import EntryPage from '../../src/pages/EntryPage';
import Simpress from '../../src/api/Simpress';
import { testEntryData } from '../fixtures/testEntryData';
import type { RenderResult } from '@testing-library/react';

vi.mock('../../src/api/Simpress');
const SimpressMock = vi.mocked(Simpress);

const renderEntryPage = (): RenderResult => {
  return render(
    <MemoryRouter initialEntries={['/test.html']}>
      <Routes>
        <Route path="/*" element={<EntryPage />} />
      </Routes>
    </MemoryRouter>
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
      <MemoryRouter>
        <EntryPage />
      </MemoryRouter>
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

  it('does not scroll on the initial POP navigation', async () => {
    const scrollTo = vi.spyOn(window, 'scrollTo');
    SimpressMock.getEntry.mockResolvedValue(testEntryData);
    renderEntryPage();
    act(() => {
      vi.runAllTimers();
    });
    await screen.findByRole('heading', { level: 1, name: 'test1' });

    expect(scrollTo).not.toHaveBeenCalled();
  });

  it('scrolls to the top on PUSH navigation', async () => {
    const scrollTo = vi.spyOn(window, 'scrollTo');
    SimpressMock.getEntry.mockResolvedValue(testEntryData);
    renderEntryPage();
    act(() => {
      vi.runAllTimers();
    });
    fireEvent.click(await screen.findByText('test2'));
    act(() => {
      vi.runAllTimers();
    });
    await screen.findByRole('heading', { level: 1, name: 'test1' });

    expect(scrollTo).toHaveBeenCalledWith(0, 0);
  });
});
