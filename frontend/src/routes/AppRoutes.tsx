import { Navigate, Route, Routes } from 'react-router';
import { ArchivesPage, CategoryPage, EntryListPage, EntryPage } from '../pages';
import { Layout } from '../components/layout';
import { NotFound } from '../components/ui';
import { useYearOfMonth } from '../hooks';

const ArchivePageRedirectRoute = (): React.JSX.Element => {
  const yearOfMonth = useYearOfMonth();

  if (yearOfMonth === null) {
    return <Navigate to="/error" replace />;
  }

  return <Navigate to={`/archives/${yearOfMonth.year}/${String(yearOfMonth.month).padStart(2, '0')}/1`} replace />;
};

const AppRoutes = (): React.JSX.Element => {
  return (
    <Routes>
      <Route element={<Layout />}>
        <Route path="/" element={<Navigate to="/page/1" replace />} />
        <Route path="/error" element={<NotFound />} />
        <Route path="/archives/categories/:category" element={<Navigate to="1" replace />} />
        <Route path="/archives/categories/:category/:page" element={<CategoryPage />} />
        <Route path="/archives/:year/:month" element={<ArchivePageRedirectRoute />} />
        <Route path="/archives/:year/:month/:page" element={<ArchivesPage />} />
        <Route path="/page/:page" element={<EntryListPage />} />
        <Route path="/*" element={<EntryPage />} />
      </Route>
    </Routes>
  );
};

export default AppRoutes;
