export type TermType = {
  key: string
  name: string
};

export type CategoryNodeType = TermType & {
  count: number
  children: CategoryNodeType[]
};

export type TaxonomiesType = Record<string, TermType[]>;
export type EntryLinkType = Pick<EntryType, 'id' | 'title' | 'permalink' | 'cover'>;
export type EntryIndexType = Pick<EntryType, 'id' | 'title' | 'permalink' | 'date' | 'taxonomies' | 'cover' | 'description'>;

export type TocType = {
  id: string
  text: string
  level: number
};

export type EntryType = {
  id: string
  title: string
  permalink: string
  date: string | null
  lastmod: string | null
  taxonomies: TaxonomiesType
  description: string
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

export type MonthlyArchivesType = Record<string, Record<string, number>>;
