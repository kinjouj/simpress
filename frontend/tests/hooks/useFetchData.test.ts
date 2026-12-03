import { useCallback } from 'react';
import { act, renderHook, waitFor } from '@testing-library/react';
import { useFetchData } from '../../src/hooks';
import { testEntryData } from '../fixtures/testEntryData';
import type { EntryType } from '../../src/types';

describe('useFetchData', () => {
  describe('useFetchData test', () => {
    it('starts loading', () => {
      const { result } = renderHook(() => {
        const fetcher = useCallback(() => new Promise<EntryType>(() => {}), []);
        return useFetchData(fetcher);
      });
      const { data, isLoading, isError } = result.current;
      expect(isLoading).toBe(true);
      expect(isError).toBe(false);
      expect(data).toBeNull();
    });

    it('fetches data', async () => {
      const { result } = renderHook(() => {
        const fetcher = useCallback(() => Promise.resolve(testEntryData), []);
        return useFetchData(fetcher);
      });

      await waitFor(() => {
        const { data, isLoading, isError } = result.current;
        expect(isLoading).toBe(false);
        expect(isError).toBe(false);
        expect(data?.title).toBe('test1');
      });
    });

    it('skips updates after unmount', async () => {
      let resolve = (_: EntryType): void => {};
      const promise = new Promise<EntryType>((r) => { resolve = r; });
      const { result, unmount } = renderHook(() => {
        const fetcher = useCallback(() => promise, []);
        return useFetchData(fetcher);
      });
      unmount();

      await act(async () => {
        resolve(testEntryData);
        await promise;
      });

      expect(result.current.isLoading).toBe(true);
      expect(result.current.data).toBeNull();
    });
  });

  describe('if fetcher throw error', () => {
    it('sets isError on failure', async () => {
      const { result } = renderHook(() => {
        const fetcher = useCallback(() => Promise.reject(new Error('error')), []);
        return useFetchData(fetcher);
      });

      await waitFor(() => {
        const { data, isLoading, isError } = result.current;
        expect(isLoading).toBe(false);
        expect(isError).toBe(true);
        expect(data).toBeNull();
      });
    });

    it('skips updates after unmount', async () => {
      let reject = (_: Error): void => {};
      const promise = new Promise<EntryType>((_, r) => { reject = r; });
      const { result, unmount } = renderHook(() => {
        const fetcher = useCallback(() => promise, []);
        return useFetchData(fetcher);
      });
      unmount();

      await act(async () => {
        reject(new Error('error'));
        await promise.catch(() => {});
      });

      expect(result.current.isLoading).toBe(true);
      expect(result.current.isError).toBe(false);
    });
  });
});
