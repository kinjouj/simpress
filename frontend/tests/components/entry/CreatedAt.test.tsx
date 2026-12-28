import { render, screen } from '@testing-library/react';
import { MemoryRouter } from 'react-router';
import CreatedAt from '../../../src/components/entry/CreatedAt';

describe('CreatedAt Component', () => {
  it('shows linked YYYY-MM-DD date', () => {
    render(
      <MemoryRouter>
        <CreatedAt date="2000-01-01T00:00:00+09:00" />
      </MemoryRouter>
    );

    const elm = screen.queryByRole('time');
    expect(elm).toHaveTextContent('2000-01-01');
    expect(elm).toHaveAttribute('datetime', '2000-01-01');
    expect(screen.getByRole('link')).toHaveAttribute('href', '/archives/2000/01');
  });

  it('shows the date when the offset is Z', () => {
    render(
      <MemoryRouter>
        <CreatedAt date="2000-01-01T00:00:00Z" />
      </MemoryRouter>
    );

    expect(screen.getByRole('time')).toHaveTextContent('2000-01-01');
  });

  it('shows nothing when null', () => {
    render(
      <MemoryRouter>
        <CreatedAt date={null} />
      </MemoryRouter>
    );

    expect(screen.queryByRole('time')).toBeNull();
  });
});
