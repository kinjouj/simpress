import { useState } from 'react';
import { Col, Container, Row, Stack } from 'react-bootstrap';
import { Outlet, useLocation } from 'react-router';
import { PageErrorBoundary, PageToTopFloatingButton } from '../ui';
import RecentEntries from '../sidebar/RecentEntries';
import Footer from './Footer';
import Header from './Header';
import type { TocType } from '../../types';

const Layout = (): React.JSX.Element => {
  const location = useLocation();
  const [toc, setToc] = useState<TocType[]>();

  return (
    <div className="d-flex flex-column min-vh-100">
      <Header toc={toc} />
      <Container className="mt-5">
        <Row className="g-0">
          <Col lg={8}>
            <main className="flex-grow-1">
              <PageErrorBoundary key={location.pathname}>
                <Outlet context={setToc} />
              </PageErrorBoundary>
            </main>
          </Col>
          <Col xs={12} lg={4} as="aside" className="sidebar ms-auto ps-5">
            <Stack gap={3}>
              <div id="recent_entries">
                <h4>Recent Entries</h4>
                <RecentEntries />
              </div>
              {/*
              <div id="categories">
                <h4>Categories</h4>
                <SidebarCategories />
              </div>
              */}
            </Stack>
          </Col>
        </Row>
      </Container>
      <Footer />
      <PageToTopFloatingButton />
    </div>
  );
};

export default Layout;
