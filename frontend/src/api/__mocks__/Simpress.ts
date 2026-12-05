import { vi } from 'vitest';
import type { CategoryNodeType, EntriesPageType, EntryLinkType, EntryType } from '../../types';

const Simpress = {
  getEntriesByPage: vi.fn<(page: number) => Promise<EntriesPageType>>(),
  getEntriesByArchive: vi.fn<(year: number, month: number, page: number) => Promise<EntriesPageType>>(),
  getEntriesByCategory: vi.fn<(category: string, page: number) => Promise<EntriesPageType>>(),
  getEntry: vi.fn<(permalink: string) => Promise<EntryType>>(),
  getRecentEntries: vi.fn<() => Promise<EntryLinkType[]>>(),
  getCategories: vi.fn<() => Promise<CategoryNodeType[]>>(),
};

export default Simpress;
