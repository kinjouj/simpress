import { generatePath, Link } from 'react-router';
import { Temporal } from 'temporal-polyfill';

const CreatedAt = ({ date }: { date: string | null }): React.JSX.Element | null => {
  if (date === null) {
    return null;
  }

  const plainDate = Temporal.PlainDate.from(date.slice(0, 10));
  const year = plainDate.year.toString();
  const month = plainDate.month.toString().padStart(2, '0');
  const text = plainDate.toString();

  return (
    <time dateTime={text}>
      <Link to={generatePath('/archives/:year/:month', { year, month })}>{text}</Link>
    </time>
  );
};

export default CreatedAt;
