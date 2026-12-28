import Simpress from '../../src/api/Simpress';
import { testEntryData } from '../fixtures/testEntryData';

const mockFetch = vi.fn();

describe('Simpress', () => {
  beforeEach(() => {
    vi.stubGlobal('fetch', mockFetch);
  });

  it('fetches entries by page', async () => {
    mockFetch.mockResolvedValue({
      ok: true,
      json: () => Promise.resolve({ entries: [testEntryData, testEntryData], total_pages: 1 }),
    });
    const { entries, total_pages: totalPages } = await Simpress.getEntriesByPage(1);
    expect(mockFetch).toHaveBeenCalledWith('/archives/page/1.json');
    expect(entries).toHaveLength(2);
    expect(totalPages).toBe(1);
  });

  it('fetches entries by archive', async () => {
    mockFetch.mockResolvedValue({
      ok: true,
      json: () => Promise.resolve({ entries: [testEntryData], total_pages: 1 }),
    });
    const { entries, total_pages: totalPages } = await Simpress.getEntriesByArchive(2000, 1, 1);
    expect(mockFetch).toHaveBeenCalledWith('/archives/2000/01/1.json');
    expect(entries).toHaveLength(1);
    expect(totalPages).toBe(1);
  });

  it('fetches entries by category', async () => {
    mockFetch.mockResolvedValue({
      ok: true,
      json: () => Promise.resolve({ entries: [testEntryData], total_pages: 1 }),
    });
    const { entries, total_pages: totalPages } = await Simpress.getEntriesByCategory('test', 1);
    expect(mockFetch).toHaveBeenCalledWith('/archives/categories/test/1.json');
    expect(entries).toHaveLength(1);
    expect(totalPages).toBe(1);
  });

  it('fetches an entry', async () => {
    mockFetch.mockResolvedValue({
      ok: true,
      json: () => Promise.resolve(testEntryData),
    });
    const entry = await Simpress.getEntry('/test');
    expect(entry).toEqual(testEntryData);
    expect(mockFetch).toHaveBeenCalledWith('/test');
  });

  it('fetches recent entries', async () => {
    mockFetch.mockResolvedValue({
      ok: true,
      json: () => Promise.resolve([testEntryData]),
    });
    const entries = await Simpress.getRecentEntries();
    expect(entries).toEqual([testEntryData]);
    expect(mockFetch).toHaveBeenCalledWith('/recent_entries.json');
  });

  it('fetches categories', async () => {
    const categories = [{ key: 'ruby', name: 'Ruby', count: 1, children: [] }];
    mockFetch.mockResolvedValue({
      ok: true,
      json: () => Promise.resolve(categories),
    });
    const result = await Simpress.getCategories();
    expect(result).toEqual(categories);
    expect(mockFetch).toHaveBeenCalledWith('/categories.json');
  });

  it('fetches monthly archives', async () => {
    mockFetch.mockResolvedValue({
      ok: true,
      json: () => Promise.resolve({ 2000: { 1: 2 } }),
    });
    const result = await Simpress.getMonthlyArchives();
    expect(result).toEqual({ 2000: { 1: 2 } });
    expect(mockFetch).toHaveBeenCalledWith('/monthly_archives.json');
  });

  it('throws on error response', async () => {
    mockFetch.mockResolvedValue({ ok: false });

    await expect(Simpress.getEntry('/test')).rejects.toThrow('ERROR');
  });

  it('rejects a protocol-relative path', async () => {
    await expect(Simpress.getEntry('//attacker.example/x.json')).rejects.toThrow('ERROR');
    expect(mockFetch).not.toHaveBeenCalled();
  });
});
