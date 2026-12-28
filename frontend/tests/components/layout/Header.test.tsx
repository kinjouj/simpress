import { render, screen } from '@testing-library/react';
import { MemoryRouter } from 'react-router';
import Simpress from '../../../src/api/Simpress';
import Header from '../../../src/components/layout/Header';
import { testEntryData } from '../../fixtures/testEntryData';
import { QueryWrapper } from '../../helpers/QueryWrapper';
import type { TocType } from '../../../src/types';

vi.mock('../../../src/api/Simpress');
const SimpressMock = vi.mocked(Simpress);

const renderHeader = (toc?: TocType[]): void => {
  render(
    <QueryWrapper>
      <MemoryRouter>
        <Header toc={toc} />
      </MemoryRouter>
    </QueryWrapper>
  );
};

describe('Header', () => {
  beforeEach(() => {
    SimpressMock.getMonthlyArchives.mockResolvedValue({});
  });

  it('shows the header', () => {
    renderHeader();

    expect(screen.getByRole('banner')).toBeInTheDocument();
    expect(screen.getByRole('link', { name: 'frontend test' })).toHaveAttribute('href', '/');
    expect(screen.getByRole('button', { name: 'Search' })).toBeInTheDocument();
  });

  it('has a button for the table of contents', () => {
    renderHeader(testEntryData.toc);

    expect(screen.getByRole('button', { name: 'Table of Contents' })).toHaveAttribute('popovertarget', 'toc-panel');
  });

  it('has a button for the monthly archives', async () => {
    renderHeader();

    expect(await screen.findByRole('button', { name: 'Monthly Archives' })).toHaveAttribute('popovertarget', 'archives-panel');
  });
});
