import { render, screen } from '@testing-library/react';
import { MemoryRouter } from 'react-router';
import Simpress from '../../../src/api/Simpress';
import RecentEntries from '../../../src/components/sidebar/RecentEntries';
import { testEntryData } from '../../fixtures/testEntryData';
import { QueryWrapper } from '../../helpers/QueryWrapper';

vi.mock('../../../src/api/Simpress');
const SimpressMock = vi.mocked(Simpress);

describe('RecentEntries', () => {
  it('shows recent entries', async () => {
    SimpressMock.getRecentEntries.mockResolvedValue([testEntryData]);
    render(
      <QueryWrapper>
        <MemoryRouter>
          <RecentEntries />
        </MemoryRouter>
      </QueryWrapper>
    );

    const el = await screen.findAllByRole('listitem');
    expect(el).toHaveLength(1);
  });

  it('shows error on failure', async () => {
    SimpressMock.getRecentEntries.mockRejectedValue(new Error('ERROR'));
    render(
      <QueryWrapper>
        <MemoryRouter>
          <RecentEntries />
        </MemoryRouter>
      </QueryWrapper>
    );

    expect(await screen.findByText('Error')).toBeInTheDocument();
  });
});
