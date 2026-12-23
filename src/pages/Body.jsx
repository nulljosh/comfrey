import { Link } from 'react-router-dom';
import BodyMap from '../components/BodyMap';
import { FOOT, HAND } from '../data/bodyShapes';
import CatIcon from '../components/CatIcon';
import SummaryCard, { ShowAll } from '../components/SummaryCard';
import { useSessions } from '../context/SessionContext';
import { shortDate } from '../utils/date';

const MAPS = [
  ['Belly', 'Where organ pain shows up', '/abdomen'],
  ['Acupuncture', 'Points along each meridian', '/meridians'],
];

export default function Body() {
  const { sessions } = useSessions();
  return (
    <main className="page summary">
      <h1 className="sum-title">Body</h1>
      <section className="sum-section">
        <Link to="/feet" className="sum-card body-hero">
          <BodyMap shape={FOOT} zones={[]} label="" /><BodyMap shape={HAND} zones={[]} label="" />
          <div><h2>Reflexology</h2><p>Find a point on your foot or hand, and learn how to press it.</p></div>
        </Link>
        <SummaryCard cat="body" label="What hurts?" to="/symptom-finder"><p className="sum-text">Pick a symptom and see which points to press.</p></SummaryCard>
      </section>
      <section className="sum-section">
        <div className="sum-head"><h2>More maps</h2></div>
        <div className="sum-list">
          {MAPS.map(([name, about, to]) => (
            <Link key={to} to={to} className="browse-row body-row"><CatIcon cat="body" size={22} /><div>{name}<small>{about}</small></div><span aria-hidden="true">&rsaquo;</span></Link>
          ))}
        </div>
      </section>
      {sessions.length > 0 && (
        <section className="sum-section">
          <div className="sum-head"><h2>Recent sessions</h2></div>
          <div className="sum-list">
            {sessions.slice(0, 3).map((s) => (
              <div key={s.id} className="browse-row">{s.type === 'reflexology' ? s.zone : s.point}<span className="body-when">{shortDate(s.date)}</span></div>
            ))}
          </div>
          <ShowAll to="/sessions">Show all sessions</ShowAll>
        </section>
      )}
      <p className="mx-fine">Reflexology can feel good and help you relax. It doesn&rsquo;t diagnose or treat illness. See a doctor about pain that is bad, new or won&rsquo;t go away.</p>
    </main>
  );
}
