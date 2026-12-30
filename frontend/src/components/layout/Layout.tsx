import { Component } from 'react';
import { Col, Container, Row } from 'react-bootstrap';
import { Outlet, useLocation } from 'react-router';
import { NotFound, PageToTopFloatingButton } from '../ui';
import Header from './Header';

type PageErrorBoundaryState = {
  hasError: boolean
};

class PageErrorBoundary extends Component<{ children: React.ReactNode }, PageErrorBoundaryState> {
  public state: PageErrorBoundaryState = { hasError: false };

  public static getDerivedStateFromError(): PageErrorBoundaryState {
    return { hasError: true };
  }

  public render(): React.ReactNode {
    return this.state.hasError ? <NotFound /> : this.props.children;
  }
}

const Layout = (): React.JSX.Element => {
  const location = useLocation();

  return (
    <div className="d-flex flex-column min-vh-100">
      <Header />
      <Container className="flex-grow-1 mt-5">
        <Row className="g-0">
          <Col lg={8} className="mx-auto">
            <main>
              <PageErrorBoundary key={location.pathname}>
                <Outlet />
              </PageErrorBoundary>
            </main>
          </Col>
        </Row>
      </Container>
      <footer className="text-center mt-5 py-5">
        Powered by simpress(octopress like site generator)
      </footer>
      <PageToTopFloatingButton />
    </div>
  );
};

export default Layout;
