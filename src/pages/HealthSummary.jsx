import { useState, useMemo } from 'react';
import { useDoseLog } from '../hooks/useDoseLog';
import { useSubstances } from '../hooks/useSubstances';
import { useBiometrics } from '../hooks/useBiometrics';
import { useLabResults } from '../hooks/useLabResults';
import PinnedCards from '../components/PinnedCards';
import LogEntry from '../components/LogEntry';
import AddEntryModal from '../components/AddEntryModal';
import SummaryCard, { ShowAll } from '../components/SummaryCard';
import { topInsights, insightText } from '../utils/insightEngine';

// Lab findings wear the labs colour; everything else on this list is read from the dose log and biometrics.
function InsightCard({ insight, getName }) {
  const text = insightText(insight, getName);
  if (!text) return null;
  const lab = insight.type === 'lab_flag' || insight.type === 'lab_trend';
  return (
    <SummaryCard cat={lab ? 'labs' : 'heart'} label={lab ? 'Lab results' : 'Trends'} to={lab ? '/lab-results' : '/insights'}>
      <p className="sum-text">{text[0].toUpperCase() + text.slice(1)}</p>
    </SummaryCard>
  );
}

export default function HealthSummary() {
  const { addEntry, deleteEntry, getEntries, getActive } = useDoseLog();
  const { getById } = useSubstances();
  const { entries: bioEntries, getLatest, getRadarData } = useBiometrics();
  const { results: labResults } = useLabResults();
  const [showModal, setShowModal] = useState(false);
  const [allDoses, setAllDoses] = useState(false);

  const active = getActive();
  const activeSubIds = [...new Set(active.map(e => e.substanceId))];
  const allEntries = getEntries();
  const recent = allDoses ? allEntries : allEntries.slice(0, 5);

  const latest = getLatest();
  const healthScore = useMemo(() => {
    if (!latest) return null;
    const radar = getRadarData(latest);
    if (!radar.values.length) return null;
    return Math.round(radar.values.reduce((s, v) => s + v, 0) / radar.values.length);
  }, [latest, getRadarData]);

  const insights = useMemo(() => {
    return topInsights(allEntries, bioEntries, labResults);
  }, [allEntries, bioEntries, labResults]);

  function getName(id) {
    return getById(id)?.name || id;
  }

  return (
    <main className="page summary">
      <h1 className="sum-title">Health</h1>

      <section className="sum-section">
        <SummaryCard cat="meds" label="Doses" when="Last 24 hours" value={active.length} unit={active.length === 1 ? 'dose' : 'doses'}>
          <p className="sum-text">{activeSubIds.length ? activeSubIds.map(getName).join(', ') : 'Nothing logged in the last 24 hours.'}</p>
          <button type="button" className="sum-log" onClick={() => setShowModal(true)}>Log a dose</button>
        </SummaryCard>
      </section>

      <PinnedCards />

      <section className="sum-section">
        {healthScore != null && (
          <SummaryCard cat="heart" label="Health score" to="/biometrics" value={healthScore} unit="of 100"
            when={new Date(latest.date + 'T12:00').toLocaleDateString(undefined, { month: 'short', day: 'numeric' })} />
        )}
        <ShowAll to="/biometrics">Show all health data</ShowAll>
      </section>

      {insights.length > 0 && (
        <section className="sum-section">
          <div className="sum-head"><h2>Highlights</h2></div>
          {insights.slice(0, 3).map((ins, i) => (
            <InsightCard key={i} insight={ins} getName={getName} />
          ))}
          <ShowAll to="/insights">Show all highlights</ShowAll>
        </section>
      )}

      <section className="sum-section">
        <div className="sum-head"><h2>Recent doses</h2></div>
        {recent.length === 0 ? (
          <div className="sum-card sum-note">Nothing logged yet. Your doses will show here.</div>
        ) : (
          <div className="sum-list">
            {recent.map(entry => (
              <LogEntry key={entry.id} entry={entry} onDelete={deleteEntry} />
            ))}
          </div>
        )}
        {!allDoses && allEntries.length > 5 && <ShowAll onClick={() => setAllDoses(true)}>Show all {allEntries.length} doses</ShowAll>}
      </section>

      {showModal && (
        <AddEntryModal onAdd={addEntry} onClose={() => setShowModal(false)} />
      )}
    </main>
  );
}
