import { Button } from 'react-bootstrap';
import { Link } from 'react-router';
import { useQuery } from '@tanstack/react-query';
import Simpress from '../../api/Simpress';

const MonthlyArchives = (): React.JSX.Element | null => {
  const { data } = useQuery({ queryKey: ['monthlyArchives'], queryFn: () => Simpress.getMonthlyArchives() });

  if (data === undefined) {
    return null;
  }

  return (
    <>
      <Button variant="primary" aria-label="Monthly Archives" popoverTarget="archives-panel">
        <i className="fa-solid fa-calendar-days" aria-hidden="true" />
      </Button>
      <div id="archives-panel" popover="auto" className="p-2">
        <h6 className="text-center">Archives</h6>
        <div className="monthly-archives">
          {/* integer keys are always enumerated in ascending order */}
          {Object.entries(data).reverse().map(([year, months]) => (
            <details key={year}>
              <summary>{year}</summary>
              <ul className="ms-3">
                {Object.entries(months).map(([month, count]) => (
                  <li key={month}>
                    <Link to={`/archives/${year}/${month.padStart(2, '0')}`}>{month} ({count})</Link>
                  </li>
                ))}
              </ul>
            </details>
          ))}
        </div>
      </div>
    </>
  );
};

export default MonthlyArchives;
