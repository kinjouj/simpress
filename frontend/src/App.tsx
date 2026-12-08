import { BrowserRouter } from 'react-router';
import AppRoutes from './routes/AppRoutes';

const App = (): React.JSX.Element => {
  return (
    <BrowserRouter>
      <AppRoutes />
    </BrowserRouter>
  );
};

export default App;
