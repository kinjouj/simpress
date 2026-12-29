import { render, screen } from '@testing-library/react';
import { MemoryRouter } from 'react-router';
import Header from '../../../src/components/layout/Header';

const renderHeader = (): void => {
  render(
    <MemoryRouter>
      <Header />
    </MemoryRouter>
  );
};

describe('Header', () => {
  it('shows the header', () => {
    renderHeader();

    expect(screen.getByRole('banner')).toBeInTheDocument();
    expect(screen.getByRole('link', { name: 'frontend test' })).toHaveAttribute('href', '/');
    expect(screen.getByRole('button', { name: 'Search' })).toBeInTheDocument();
  });
});
