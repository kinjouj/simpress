import { fireEvent, render, screen } from '@testing-library/react';
import { Link, MemoryRouter } from 'react-router';
import { useScrollToTop } from '../../src/hooks';

const ScrollToTopProbe = ({ ready }: { ready: boolean }): React.JSX.Element => {
  useScrollToTop(ready);

  return <Link to="/next">navigate</Link>;
};

describe('useScrollToTop', () => {
  it('does not scroll on PUSH navigation until the content is ready', () => {
    const scrollTo = vi.spyOn(window, 'scrollTo');
    render(
      <MemoryRouter>
        <ScrollToTopProbe ready={false} />
      </MemoryRouter>
    );
    fireEvent.click(screen.getByRole('link', { name: 'navigate' }));

    expect(scrollTo).not.toHaveBeenCalled();
  });

  it('does not scroll on POP navigation', () => {
    const scrollTo = vi.spyOn(window, 'scrollTo');
    render(
      <MemoryRouter>
        <ScrollToTopProbe ready />
      </MemoryRouter>
    );

    expect(scrollTo).not.toHaveBeenCalled();
  });

  it('scrolls to the top on PUSH navigation when the content is ready', () => {
    const scrollTo = vi.spyOn(window, 'scrollTo');
    render(
      <MemoryRouter>
        <ScrollToTopProbe ready />
      </MemoryRouter>
    );
    fireEvent.click(screen.getByRole('link', { name: 'navigate' }));

    expect(scrollTo).toHaveBeenCalledWith(0, 0);
  });
});
