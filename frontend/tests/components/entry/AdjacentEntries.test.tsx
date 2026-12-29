import { render, screen, type RenderResult } from '@testing-library/react';
import { MemoryRouter } from 'react-router';
import AdjacentEntries from '../../../src/components/entry/AdjacentEntries';
import type { EntryLinkType } from '../../../src/types';

const renderWithRouter = ({ next, prev }: { next: EntryLinkType | null, prev: EntryLinkType | null }): RenderResult => {
  return render(
    <MemoryRouter>
      <AdjacentEntries next={next} prev={prev} />
    </MemoryRouter>
  );
};

describe('AdjacentEntries', () => {
  const nextSummary = {
    id: 'entry-456',
    title: 'Newer Entry',
    permalink: '/newer-entry',
    cover: '/images/no_image.webp',
  };

  const prevSummary = {
    id: 'entry-789',
    title: 'Older Entry',
    permalink: '/older-entry',
    cover: '/images/no_image.webp',
  };

  it('shows both links', () => {
    renderWithRouter({ next: nextSummary, prev: prevSummary });

    expect(screen.getByRole('link', { name: new RegExp(nextSummary.title) })).toBeInTheDocument();
    expect(screen.getByRole('link', { name: new RegExp(prevSummary.title) })).toBeInTheDocument();
  });

  it('links next with rel="prev"', () => {
    renderWithRouter({ next: nextSummary, prev: prevSummary });

    const link = screen.getByRole('link', { name: new RegExp(nextSummary.title) });
    expect(link).toHaveAttribute('href', nextSummary.permalink);
    expect(link).toHaveAttribute('rel', 'prev');
  });

  it('links prev with rel="next"', () => {
    renderWithRouter({ next: nextSummary, prev: prevSummary });

    const link = screen.getByRole('link', { name: new RegExp(prevSummary.title) });
    expect(link).toHaveAttribute('href', prevSummary.permalink);
    expect(link).toHaveAttribute('rel', 'next');
  });

  it('hides next link when null', () => {
    renderWithRouter({ next: null, prev: prevSummary });

    expect(screen.queryByRole('link', { name: new RegExp(nextSummary.title) })).not.toBeInTheDocument();
    expect(screen.getByRole('link', { name: new RegExp(prevSummary.title) })).toBeInTheDocument();
  });

  it('hides prev link when null', () => {
    renderWithRouter({ next: nextSummary, prev: null });

    expect(screen.getByRole('link', { name: new RegExp(nextSummary.title) })).toBeInTheDocument();
    expect(screen.queryByRole('link', { name: new RegExp(prevSummary.title) })).not.toBeInTheDocument();
  });

  it('shows empty if both null', () => {
    renderWithRouter({ next: null, prev: null });

    expect(screen.queryByRole('link')).not.toBeInTheDocument();
  });
});
