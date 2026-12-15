import type { FetchState } from '../types';

type FetchAction<T> = { type: 'FETCH_START' } | { type: 'FETCH_COMPLETE', payload: T } | { type: 'FETCH_ERROR' };

export const fetchReducer = <T>(state: FetchState<T>, action: FetchAction<T>): FetchState<T> => {
  switch (action.type) {
    case 'FETCH_START':
      return state.isLoading ? state : { data: null, isLoading: true, isError: false };

    case 'FETCH_COMPLETE':
      return { data: action.payload, isLoading: false, isError: false };

    case 'FETCH_ERROR':
      return { data: null, isLoading: false, isError: true };
  }
};
