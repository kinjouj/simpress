import { Button, Container, Nav, Navbar } from 'react-bootstrap';
import SearchButton from './SearchButton';

const Header = (): React.JSX.Element => {
  return (
    <>
      <Navbar className="p-0 sticky-top" expand>
        <Container className="p-0" fluid>
          <Navbar.Collapse className="p-3">
            <Nav className="gap-3">
              <Nav.Item>
                <Button href="/" aria-label="Home">
                  <i className="fa-solid fa-home" aria-hidden="true" />
                </Button>
              </Nav.Item>
              <Nav.Item>
                <Button href="https://x.com" aria-label="X">
                  <i className="fa-brands fa-x-twitter" aria-hidden="true" />
                </Button>
              </Nav.Item>
            </Nav>
            <Nav className="ms-auto mx-2 gap-3">
              <Nav.Item>
                <SearchButton />
              </Nav.Item>
            </Nav>
          </Navbar.Collapse>
        </Container>
      </Navbar>
      <header>
        <div className="logo text-center py-6">
          <a href="/" className="fw-bold">frontend test</a>
        </div>
      </header>
    </>
  );
};

export default Header;
