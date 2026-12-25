import type { TocType } from '../../types';

const handleClick = (event: React.MouseEvent<HTMLAnchorElement>): void => {
  event.preventDefault();
  document.getElementById(event.currentTarget.hash.slice(1))?.scrollIntoView({ behavior: 'smooth' });
};

const TableOfContents = ({ toc }: { toc: TocType[] }): React.JSX.Element | null => {
  if (toc.length <= 1) {
    return null;
  }

  const base = Math.min(...toc.map((item) => item.level));

  return (
    <div className="entry-toc rounded-3 p-2">
      <h6 className="text-center">Table of Contents</h6>
      {toc.map((item) => (
        <a key={item.id} href={`#${item.id}`} className={`d-block p-1 overflow-hidden ms-${item.level - base}`} onClick={handleClick}>
          {item.text}
        </a>
      ))}
    </div>
  );
};

export default TableOfContents;
