import { render, screen, waitFor } from '@testing-library/react';
import { MemoryRouter } from 'react-router';
import { QueryClient, QueryClientProvider } from '@tanstack/react-query';
import Simpress from '../../../src/api/Simpress';
import MonthlyArchives from '../../../src/components/layout/MonthlyArchives';
import { QueryWrapper } from '../../helpers/QueryWrapper';

vi.mock('../../../src/api/Simpress');
const SimpressMock = vi.mocked(Simpress);

describe('MonthlyArchives', () => {
  it('shows newer years first and months in ascending order', async () => {
    SimpressMock.getMonthlyArchives.mockResolvedValue({ 2025: { 3: 2 }, 2026: { 12: 7, 1: 3 } });
    render(
      <QueryWrapper>
        <MemoryRouter>
          <MonthlyArchives />
        </MemoryRouter>
      </QueryWrapper>
    );

    const links = await screen.findAllByRole('link', { hidden: true });
    expect(links.map((link) => link.textContent)).toEqual(['1 (3)', '12 (7)', '3 (2)']);
    expect(links[0]).toHaveAttribute('href', '/archives/2026/01');
  });

  it('renders nothing on failure', async () => {
    SimpressMock.getMonthlyArchives.mockRejectedValue(new Error('ERROR'));
    const client = new QueryClient({ defaultOptions: { queries: { retry: false } } });
    const { container } = render(
      <QueryClientProvider client={client}>
        <MemoryRouter>
          <MonthlyArchives />
        </MemoryRouter>
      </QueryClientProvider>
    );

    await waitFor(() => expect(client.getQueryState(['monthlyArchives'])?.status).toBe('error'));
    expect(container).toBeEmptyDOMElement();
  });
});
