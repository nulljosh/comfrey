import { Link } from 'react-router-dom';
import CatIcon from './CatIcon';

const Chevron = () => (
  <svg className="sum-chevron" width="8" height="13" viewBox="0 0 8 13" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true"><path d="M1.5 1.5l5 5-5 5" /></svg>
);

// The Apple Health card: category glyph and name in colour, the date on the right, one big rounded number, a small chart.
export default function SummaryCard({ cat, label, when, value, unit, to, chart, children }) {
  const body = (
    <>
      <div className="sum-top">
        <span className={`sum-name cat-${cat}`}><CatIcon cat={cat} />{label}</span>
        {when && <span className="sum-when">{when}</span>}
        {to && <Chevron />}
      </div>
      {value != null && (
        <div className="sum-main">
          <span className={`sum-value${unit ? '' : ' sum-none'}`}>{value}{unit && <small>{unit}</small>}</span>
          {chart}
        </div>
      )}
      {children}
    </>
  );
  return to ? <Link to={to} className="sum-card">{body}</Link> : <div className="sum-card">{body}</div>;
}

// "Show all ..." row. A link when it goes somewhere, a button when it opens the list in place.
export function ShowAll({ to, onClick, children }) {
  return to
    ? <Link to={to} className="sum-all">{children}<Chevron /></Link>
    : <button type="button" className="sum-all" onClick={onClick}>{children}</button>;
}

// Last readings as bars, the newest one in full colour.
export function Bars({ values, cat }) {
  if (values.length < 2) return null;
  const max = Math.max(...values), min = Math.min(...values), span = max - min || 1;
  const w = 6, gap = 4, h = 36;
  return (
    <svg className={`cat-${cat}`} width={values.length * (w + gap) - gap} height={h} aria-hidden="true">
      {values.map((v, i) => {
        const bh = 8 + ((v - min) / span) * (h - 8);
        return <rect key={i} x={i * (w + gap)} y={h - bh} width={w} height={bh} rx="3" fill="currentColor" opacity={i === values.length - 1 ? 1 : 0.3} />;
      })}
    </svg>
  );
}
