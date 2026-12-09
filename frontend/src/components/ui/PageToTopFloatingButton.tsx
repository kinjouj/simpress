import { useCallback } from 'react';
import { Button } from 'react-bootstrap';

const PageToTopFloatingButton = (): React.JSX.Element => {
  const onClickHandler = useCallback((): void => {
    window.scrollTo({ top: 0, behavior: 'smooth' });
  }, []);

  return (
    <Button type="button" aria-label="page to top" className="top-elevator" onClick={onClickHandler}>
      <i className="fa-solid fa-arrow-up" aria-hidden="true" />
    </Button>
  );
};

export default PageToTopFloatingButton;
