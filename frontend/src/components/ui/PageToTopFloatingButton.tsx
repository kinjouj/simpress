import { Button } from 'react-bootstrap';

const handleClick = (): void => window.scrollTo({ top: 0, behavior: 'smooth' });

const PageToTopFloatingButton = (): React.JSX.Element => {
  return (
    <Button type="button" className="top-elevator" aria-label="page to top" onClick={handleClick}>
      <i className="fa-solid fa-arrow-up" aria-hidden="true" />
    </Button>
  );
};

export default PageToTopFloatingButton;
