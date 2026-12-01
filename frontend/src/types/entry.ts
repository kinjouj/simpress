export type TaxonomyType = {
  key: string
  name: string
  count?: number
  children?: TaxonomyType[]
};

export type TaxonomiesType = Record<string, TaxonomyType[]>;
export type EntryLinkType = Pick<EntryType, 'id' | 'title' | 'permalink' | 'cover'>;
export type EntryIndexType = Pick<EntryType, 'id' | 'title' | 'permalink' | 'date' | 'taxonomies' | 'cover' | 'description'>;

export type TocType = {
  id: string
  text: string
  children: Omit<TocType, 'children'>[]
};

export type EntryType = {
  id: string
  title: string
  permalink: string
  date: string | null
  lastmod: string | null
  taxonomies: TaxonomiesType
  description?: string
  cover: string
  content: string
  toc: TocType[]
  next: EntryLinkType | null
  prev: EntryLinkType | null
  similarities?: EntryLinkType[]
};

export type EntriesPageType = {
  entries: EntryIndexType[]
  total_pages: number
};
