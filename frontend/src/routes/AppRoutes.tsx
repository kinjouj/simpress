import { Navigate, Route, Routes } from 'react-router';
import { ArchivesPage, CategoryPage, EntryListPage, EntryPage } from '../pages';
import { Layout, NotFound } from '../components';
import { useCategory, useYearOfMonth } from '../hooks';

const CategoryRedirectRoute = (): React.JSX.Element => {
  const category = useCategory();

  if (category === null) {
    return <Navigate to="/error" replace />;
  }

  return <Navigate to={`/archives/categories/${category}/1`} replace />;
};

const ArchivePageRedirectRoute = (): React.JSX.Element => {
  const { year, month } = useYearOfMonth();

  if (year === null || month === null) {
    return <Navigate to="/error" replace />;
  }

  return <Navigate to={`/archives/${year}/${String(month).padStart(2, '0')}/1`} replace />;
};

const AppRoutes = (): React.JSX.Element => {
  return (
    <Routes>
      <Route element={<Layout />}>
        <Route path="/" element={<Navigate to="/page/1" replace />} />
        <Route path="/error" element={<NotFound />} />
        <Route path="/archives/categories/:category" element={<CategoryRedirectRoute />} />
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
