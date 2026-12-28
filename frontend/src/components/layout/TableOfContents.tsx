import { Badge, Button, CloseButton } from 'react-bootstrap';
import type { TocType } from '../../types';

const handleClick = (event: React.MouseEvent<HTMLAnchorElement>): void => {
  event.preventDefault();
  document.getElementById(event.currentTarget.hash.slice(1))?.scrollIntoView({ behavior: 'smooth' });
};

const TableOfContents = ({ toc = [] }: { toc?: TocType[] }): React.JSX.Element | null => {
  if (toc.length <= 1) {
    return null;
  }

  const base = Math.min(...toc.map((item) => item.level));

  return (
    <>
      <Button className="position-relative" popoverTarget="toc-panel" aria-label="Table of Contents">
        <i className="fa-solid fa-list" aria-hidden="true" />
        <Badge bg="info" className="position-absolute top-0 start-100 translate-middle" pill>{toc.length}</Badge>
      </Button>
      <div id="toc-panel" popover="manual" className="entry-toc px-2 pb-2">
        <h6 className="sticky-top text-center py-3">
          Table of Contents
          <CloseButton className="position-absolute top-50 end-0 translate-middle-y" popoverTarget="toc-panel" popoverTargetAction="hide" />
        </h6>
        {toc.map((item) => (
          <a key={item.id} href={`#${item.id}`} className={`d-block p-1 overflow-hidden ms-${item.level - base}`} onClick={handleClick}>
            {item.text}
          </a>
        ))}
      </div>
    </>
  );
};

export default TableOfContents;
