import { useState } from 'react';
import { QueryClient, QueryClientProvider } from '@tanstack/react-query';

export const QueryWrapper = ({ children }: { children: React.ReactNode }): React.JSX.Element => {
  const [client] = useState(() => new QueryClient({ defaultOptions: { queries: { retry: false } } }));

  return <QueryClientProvider client={client}>{children}</QueryClientProvider>;
};
