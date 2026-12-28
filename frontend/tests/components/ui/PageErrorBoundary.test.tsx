import { render, screen } from '@testing-library/react';
import PageErrorBoundary from '../../../src/components/ui/PageErrorBoundary';

const Thrower = (): React.JSX.Element => {
  throw new Error('ERROR');
};

describe('PageErrorBoundary', () => {
  it('shows the children', () => {
    render(
      <PageErrorBoundary>
        <div>content</div>
      </PageErrorBoundary>
    );

    expect(screen.getByText('content')).toBeInTheDocument();
  });

  it('shows Not Found on error', () => {
    vi.spyOn(console, 'error').mockImplementation(() => {});
    render(
      <PageErrorBoundary>
        <Thrower />
      </PageErrorBoundary>
    );

    expect(screen.getByText('Not Found')).toBeInTheDocument();
  });
});
