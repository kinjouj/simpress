import { render, screen } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import TableOfContents from '../../../src/components/layout/TableOfContents';
import { testEntryData } from '../../fixtures/testEntryData';
import type { TocType } from '../../../src/types';

describe('TableOfContents', () => {
  it('hides single item', () => {
    const toc: TocType[] = [testEntryData.toc[0]];
    const { container } = render(<TableOfContents toc={toc} />);

    expect(container).toBeEmptyDOMElement();
  });

  it('shows headings and links', () => {
    render(<TableOfContents toc={testEntryData.toc} />);

    expect(screen.getByText('Table of Contents')).toBeInTheDocument();
    expect(screen.getByRole('link', { name: testEntryData.toc[0].text })).toBeInTheDocument();
    expect(screen.getByRole('link', { name: testEntryData.toc[1].text })).toBeInTheDocument();
  });

  it('has a button that shows the panel', () => {
    render(<TableOfContents toc={testEntryData.toc} />);

    expect(screen.getByRole('button', { name: 'Table of Contents' })).toHaveAttribute('popovertarget', 'toc-panel');
  });

  it('has a button that hides the panel', () => {
    render(<TableOfContents toc={testEntryData.toc} />);

    const button = screen.getByRole('button', { name: 'Close' });
    expect(button).toHaveAttribute('popovertarget', 'toc-panel');
    expect(button).toHaveAttribute('popovertargetaction', 'hide');
  });

  it('links to section anchors', () => {
    render(<TableOfContents toc={testEntryData.toc} />);

    expect(screen.getByRole('link', { name: testEntryData.toc[0].text })).toHaveAttribute('href', `#${testEntryData.toc[0].id}`);
    expect(screen.getByRole('link', { name: testEntryData.toc[1].text })).toHaveAttribute('href', `#${testEntryData.toc[1].id}`);
  });

  it('indents by level from the shallowest heading', () => {
    const toc: TocType[] = [
      { id: 'section-1', text: 'Intro', level: 3 },
      { id: 'section-2', text: 'Detail', level: 4 },
      { id: 'section-3', text: 'More Detail', level: 5 },
      { id: 'section-4', text: 'Summary', level: 2 },
    ];
    render(<TableOfContents toc={toc} />);

    const links = screen.getAllByRole('link').map((link) => link.textContent);
    expect(links).toEqual(['Intro', 'Detail', 'More Detail', 'Summary']);

    expect(screen.getByRole('link', { name: 'Intro' })).toHaveClass('ms-1');
    expect(screen.getByRole('link', { name: 'Detail' })).toHaveClass('ms-2');
    expect(screen.getByRole('link', { name: 'More Detail' })).toHaveClass('ms-3');
    expect(screen.getByRole('link', { name: 'Summary' })).toHaveClass('ms-0');
  });

  describe('when a link is clicked', () => {
    it('prevents default navigation', () => {
      render(<TableOfContents toc={testEntryData.toc} />);

      const link = screen.getByRole('link', { name: testEntryData.toc[0].text });
      const clickEvent = new MouseEvent('click', { bubbles: true, cancelable: true });
      link.dispatchEvent(clickEvent);
      expect(clickEvent.defaultPrevented).toBe(true);
    });

    it('scrolls to the section', async () => {
      render(<TableOfContents toc={testEntryData.toc} />);

      const target = document.createElement('div');
      target.id = testEntryData.toc[0].id;
      document.body.appendChild(target);

      const scrollIntoView = vi.fn();
      target.scrollIntoView = scrollIntoView;

      const user = userEvent.setup();
      await user.click(screen.getByRole('link', { name: testEntryData.toc[0].text }));
      expect(scrollIntoView).toHaveBeenCalledWith({ behavior: 'smooth' });

      document.body.removeChild(target);
    });

    it('ignores missing sections', async () => {
      render(<TableOfContents toc={testEntryData.toc} />);

      const other = document.createElement('div');
      const scrollIntoView = vi.fn();
      other.scrollIntoView = scrollIntoView;
      document.body.appendChild(other);

      const user = userEvent.setup();
      await user.click(screen.getByRole('link', { name: testEntryData.toc[0].text }));
      expect(scrollIntoView).not.toHaveBeenCalled();

      document.body.removeChild(other);
    });
  });
});
