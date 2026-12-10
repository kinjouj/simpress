import { Component } from 'react';
import NotFound from './NotFound';

type ErrorBoundaryProps = {
  children: React.ReactNode
};

type ErrorBoundaryState = {
  hasError: boolean
};

export default class ErrorBoundary extends Component<ErrorBoundaryProps, ErrorBoundaryState> {
  public state: ErrorBoundaryState = { hasError: false };

  public static getDerivedStateFromError(): ErrorBoundaryState {
    return { hasError: true };
  }

  public render(): React.ReactNode {
    return this.state.hasError ? <NotFound /> : this.props.children;
  }
}
