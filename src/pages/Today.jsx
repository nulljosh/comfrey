import HabitCard from '../components/HabitCard';
import SummaryCard, { ShowAll } from '../components/SummaryCard';
import { TRACKS } from '../data/maxxing';
import { useDoseLog } from '../hooks/useDoseLog';

export default function Today() {
  const { getActive } = useDoseLog();
  const doses = getActive().length;
  return (
    <main className="page summary">
      <h1 className="sum-title">Today</h1>
      {Object.entries(TRACKS).map(([track, { path, title }]) => (
        <section key={track} className="sum-section">
          <HabitCard track={track} />
          <ShowAll to={path}>All {title.toLowerCase()} habits</ShowAll>
        </section>
      ))}
      <section className="sum-section">
        <SummaryCard cat="body" label="What hurts?" to="/symptom-finder"><p className="sum-text">Find the points to press.</p></SummaryCard>
        <SummaryCard cat="meds" label="Medications and health" to="/summary">
          <p className="sum-text">{doses ? `${doses} ${doses === 1 ? 'dose' : 'doses'} in the last 24 hours.` : 'Log a dose or see your numbers.'}</p>
        </SummaryCard>
      </section>
    </main>
  );
}
