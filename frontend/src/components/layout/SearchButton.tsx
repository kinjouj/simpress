import { useCallback, useState } from 'react';
import { Button, Form, InputGroup, Modal } from 'react-bootstrap';

const SearchButton = (): React.JSX.Element => {
  const [show, setShow] = useState(false);
  const handleClose = useCallback((): void => setShow(false), []);
  const handleShow = useCallback((): void => setShow(true), []);

  return (
    <>
      <Button variant="primary" aria-label="Search" onClick={handleShow}>
        <i className="fa-solid fa-magnifying-glass" aria-hidden="true" />
      </Button>
      <Modal show={show} contentClassName="bg-transparent border-0" onHide={handleClose} centered>
        <Modal.Body>
          <Form action="https://www.google.com/search" method="GET" onSubmit={handleClose}>
            <InputGroup>
              <input type="hidden" name="hl" value="ja" />
              <input type="hidden" name="sitesearch" value="example.com" />
              <Form.Control type="search" name="q" placeholder="Search" className="rounded-2 py-4" autoFocus />
            </InputGroup>
          </Form>
        </Modal.Body>
      </Modal>
    </>
  );
};

export default SearchButton;
