import { render, screen } from '@testing-library/react';
import ErrorBoundary from '../../../src/components/ui/ErrorBoundary';

const Thrower = (): React.JSX.Element => {
  throw new Error('ERROR');
};

describe('ErrorBoundary', () => {
  it('shows the children', () => {
    render(
      <ErrorBoundary>
        <div>content</div>
      </ErrorBoundary>
    );

    expect(screen.getByText('content')).toBeInTheDocument();
  });

  it('shows Not Found on error', () => {
    vi.spyOn(console, 'error').mockImplementation(() => {});
    render(
      <ErrorBoundary>
        <Thrower />
      </ErrorBoundary>
    );

    expect(screen.getByText('Not Found')).toBeInTheDocument();
  });
});
