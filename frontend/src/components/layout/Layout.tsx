import { Component } from 'react';
import { Col, Container, Row } from 'react-bootstrap';
import { Outlet, useLocation } from 'react-router';
import { NotFound, PageToTopFloatingButton } from '../ui';
import Footer from './Footer';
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
      <Container className="mt-5">
        <Row className="g-0">
          <Col lg={8} className="mx-auto">
            <main className="flex-grow-1">
              <PageErrorBoundary key={location.pathname}>
                <Outlet />
              </PageErrorBoundary>
            </main>
          </Col>
        </Row>
      </Container>
      <Footer />
      <PageToTopFloatingButton />
    </div>
  );
};

export default Layout;
