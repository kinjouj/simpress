import { Link } from 'react-router';
import { usePaginateContext } from '../../contexts/PaginateContext';

const Paginator = ({ prefix }: { prefix: string }): React.JSX.Element => {
  const { page, totalPages } = usePaginateContext();

  return (
    <div className="paginator d-flex my-5">
      {page > 1 && (<Link to={`${prefix}/${page - 1}`} rel="prev">Prev</Link>)}
      {totalPages > page && (<Link to={`${prefix}/${page + 1}`} rel="next">Next</Link>)}
    </div>
  );
};

export default Paginator;
