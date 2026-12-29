import { render, screen } from '@testing-library/react';
import { MemoryRouter, Route, Routes } from 'react-router';
import Layout from '../../../src/components/layout/Layout';

const Thrower = (): React.JSX.Element => {
  throw new Error('ERROR');
};

describe('Layout', () => {
  it('shows the layout', () => {
    render(
      <MemoryRouter initialEntries={['/']}>
        <Routes>
          <Route element={<Layout />}>
            <Route path="/" element={<div>page content</div>} />
          </Route>
        </Routes>
      </MemoryRouter>
    );

    expect(screen.getByText('page content')).toBeInTheDocument();
  });

  it('shows Not Found on error', () => {
    vi.spyOn(console, 'error').mockImplementation(() => {});
    render(
      <MemoryRouter initialEntries={['/']}>
        <Routes>
          <Route element={<Layout />}>
            <Route path="/" element={<Thrower />} />
          </Route>
        </Routes>
      </MemoryRouter>
    );

    expect(screen.getByText('Not Found')).toBeInTheDocument();
  });
});
