import { Component } from 'react';
import NotFound from './NotFound';

type PageErrorBoundaryState = {
  hasError: boolean
};

export default class PageErrorBoundary extends Component<{ children: React.ReactNode }, PageErrorBoundaryState> {
  public state: PageErrorBoundaryState = { hasError: false };

  public static getDerivedStateFromError(): PageErrorBoundaryState {
    return { hasError: true };
  }

  public render(): React.ReactNode {
    return this.state.hasError ? <NotFound /> : this.props.children;
  }
}
