import type { EntryType, TocType } from '../../src/types';

const toc: [TocType, TocType] = [
  { id: 'section-1', text: 'toc-1', children: [] },
  { id: 'section-2', text: 'toc-2', children: [] },
];

export const testEntryData = {
  id: '1',
  title: 'test1',
  date: '2000-01-01T00:00:00+00:00',
  lastmod: '2000-01-01T00:00:00+00:00',
  permalink: '/test.html',
  cover: '/images/no_image.png',
  taxonomies: { categories: [{ key: 'test', name: 'Test' }] },
  content: 'test1',
  description: 'test1',
  prev: null,
  next: null,
  toc,
  similarities: [
    { id: '2', title: 'test2', permalink: '/test2.html', cover: '/images/no_image.webp' },
    { id: '3', title: 'test3', permalink: '/test3.html', cover: '/images/no_image.webp' },
  ],
} satisfies EntryType;
