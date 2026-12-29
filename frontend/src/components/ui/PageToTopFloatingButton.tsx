import { Button } from 'react-bootstrap';

const handleClick = (): void => window.scrollTo({ top: 0, behavior: 'smooth' });

const PageToTopFloatingButton = (): React.JSX.Element => {
  return (
    <Button type="button" aria-label="page to top" className="top-elevator" onClick={handleClick}>
      <i className="fa-solid fa-arrow-up" aria-hidden="true" />
    </Button>
  );
};

export default PageToTopFloatingButton;
