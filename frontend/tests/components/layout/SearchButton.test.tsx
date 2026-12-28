import { fireEvent, render, screen, waitFor } from '@testing-library/react';
import SearchButton from '../../../src/components/layout/SearchButton';

describe('SearchButton', () => {
  describe('when the search button is clicked', () => {
    it('shows the search form', () => {
      render(<SearchButton />);
      fireEvent.click(screen.getByRole('button', { name: 'Search' }));

      const input = screen.getByRole('searchbox');
      expect(input).toHaveAttribute('name', 'q');
      expect(input.closest('form')).toHaveAttribute('action', 'https://www.google.com/search');
    });

    it('closes the search form on submit', async () => {
      render(<SearchButton />);
      fireEvent.click(screen.getByRole('button', { name: 'Search' }));
      fireEvent.submit(screen.getByRole('searchbox'));

      await waitFor(() => {
        expect(screen.queryByRole('searchbox')).not.toBeInTheDocument();
      });
    });
  });
});
