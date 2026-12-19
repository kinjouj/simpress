import { useLayoutEffect } from 'react';
import { NavigationType, useNavigationType } from 'react-router';

export const useScrollToTop = (ready: boolean): void => {
  const navigationType = useNavigationType();

  useLayoutEffect(() => {
    if (!ready || navigationType === NavigationType.Pop) {
      return;
    }

    window.scrollTo(0, 0);
  }, [ready, navigationType]);
};
