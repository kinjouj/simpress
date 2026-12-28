import type { CategoryNodeType, EntriesPageType, EntryLinkType, EntryType, MonthlyArchivesType } from '../types';

export default class Simpress {
  public static getEntriesByPage(page: number): Promise<EntriesPageType> {
    return Simpress.getData(`/archives/page/${page}.json`);
  }

  public static getEntriesByArchive(year: number, month: number, page: number): Promise<EntriesPageType> {
    const twoDigitMonth = month.toString().padStart(2, '0');
    return Simpress.getData(`/archives/${year}/${twoDigitMonth}/${page}.json`);
  }

  public static getEntriesByCategory(category: string, page: number): Promise<EntriesPageType> {
    return Simpress.getData(`/archives/categories/${category}/${page}.json`);
  }

  public static getEntry(permalink: string): Promise<EntryType> {
    return Simpress.getData(permalink);
  }

  public static getRecentEntries(): Promise<EntryLinkType[]> {
    return Simpress.getData('/recent_entries.json');
  }

  public static getMonthlyArchives(): Promise<MonthlyArchivesType> {
    return Simpress.getData('/monthly_archives.json');
  }

  public static getCategories(): Promise<CategoryNodeType[]> {
    return Simpress.getData('/categories.json');
  }

  private static async getData<T>(path: string): Promise<T> {
    if (new URL(path, window.location.origin).origin !== window.location.origin) {
      throw new Error('ERROR');
    }

    const res = await fetch(path);

    if (!res.ok) {
      throw new Error('ERROR');
    }

    return await res.json() as T;
  }
}
