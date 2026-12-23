import { useMaxxing } from '../hooks/useMaxxing';
import { TRACKS } from '../data/maxxing';
import CatIcon from './CatIcon';

const Tick = () => <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="3.5" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true"><path d="M20 6L9 17l-5-5" /></svg>;

// Today's habits for one track: the count, the last seven days, and a row to tick for each.
export default function HabitCard({ track, m, footer }) {
  const own = useMaxxing(track);
  const { plan, isDone, toggle, doneToday, week } = m || own;
  const { title, habits } = TRACKS[track];
  const days = week.filter((d) => d.on).length;
  return (
    <div className="sum-card">
      <div className="sum-top">
        <span className={`sum-name cat-${track}`}><CatIcon cat={track} />{title}</span>
        <span className="sum-when">Today</span>
      </div>
      <div className="sum-main">
        <span className="sum-value">{doneToday}<small>of {plan.length}</small></span>
        <span className={`mx-week cat-${track}`} role="img" aria-label={`${days} of the last 7 days`}>
          {week.map(({ date, on }) => (
            <span key={+date} className={on ? 'on' : ''}><i />{date.toLocaleDateString('en-CA', { weekday: 'narrow' })}</span>
          ))}
        </span>
      </div>
      <ul className="mx-today">
        {plan.map((id) => {
          const h = habits.find((x) => x.id === id);
          return (
            <li key={id}>
              <button type="button" role="checkbox" aria-checked={isDone(id)} onClick={() => toggle(id)}>
                <span className={`mx-check cat-${track}`}>{isDone(id) && <Tick />}</span>{h.title}<small>{h.effort}</small>
              </button>
            </li>
          );
        })}
      </ul>
      {plan.length === 0 && <p className="sum-text">Nothing picked yet. Choose one or two habits to start.</p>}
      {footer}
    </div>
  );
}
