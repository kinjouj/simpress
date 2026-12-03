import { fireEvent, render, screen, waitFor } from '@testing-library/react';
import Header from '../../../src/components/layout/Header';

describe('Header', () => {
  it('shows the header', () => {
    render(<Header />);

    expect(screen.getByRole('banner')).toBeInTheDocument();
    expect(screen.getByRole('link', { name: 'frontend test' })).toHaveAttribute('href', '/');
    expect(screen.getByRole('button', { name: 'Search' })).toBeInTheDocument();
  });

  describe('when the search button is clicked', () => {
    beforeEach(() => {
      render(<Header />);
      fireEvent.click(screen.getByRole('button', { name: 'Search' }));
    });

    it('shows the search form', () => {
      const input = screen.getByRole('searchbox');

      expect(input).toHaveAttribute('name', 'q');
      expect(input.closest('form')).toHaveAttribute('action', 'https://www.google.com/search');
    });

    it('closes the search form on submit', async () => {
      fireEvent.submit(screen.getByRole('searchbox'));

      await waitFor(() => {
        expect(screen.queryByRole('searchbox')).not.toBeInTheDocument();
      });
    });
  });
});
