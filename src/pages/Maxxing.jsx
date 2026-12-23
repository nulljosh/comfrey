import { useState } from 'react';
import HabitCard from '../components/HabitCard';
import SummaryCard from '../components/SummaryCard';
import { useMaxxing } from '../hooks/useMaxxing';
import { TRACKS, EVIDENCE, MAX_PLAN, areasOf } from '../data/maxxing';

export default function Maxxing({ track }) {
  const [area, setArea] = useState('All');
  const m = useMaxxing(track);
  const { title, intro, habits, skip } = TRACKS[track];
  const shown = area === 'All' ? habits : habits.filter((h) => h.area === area);

  return (
    <main className="page summary">
      <h1 className="sum-title mx-title">{title}</h1>
      <p className="mx-intro">{intro}</p>
      <section className="sum-section"><HabitCard track={track} m={m} />
        {track === 'looks' && <SummaryCard cat="looks" label="Face scan" to="/face-scan"><p className="sum-text">Five seconds, then what to work on.</p></SummaryCard>}
      </section>

      <section className="sum-section">
        <div className="sum-head"><h2>Habits</h2><span className="mx-count">{m.plan.length} of {MAX_PLAN} picked</span></div>
        <div className="mx-chips" role="group" aria-label="Filter habits">
          {['All', ...areasOf(track)].map((a) => (
            <button key={a} type="button" aria-pressed={area === a} onClick={() => setArea(a)}>{a}</button>
          ))}
        </div>
        <div className="sum-list">
          {shown.map((h) => {
            const picked = m.plan.includes(h.id);
            return (
              <details key={h.id} className="mx-habit">
                <summary>
                  <span><b>{h.title}</b><small>{h.summary}</small></span>
                  {picked && <em>Picked</em>}
                </summary>
                <p className="mx-meta">{h.effort} &middot; {EVIDENCE[h.evidence]}</p>
                <ol>{h.steps.map((s) => <li key={s}>{s}</li>)}</ol>
                <p className="mx-note">{h.note}</p>
                <button type="button" className="mx-pick" disabled={!picked && m.full} onClick={() => (picked ? m.remove(h.id) : m.add(h.id))}>
                  {picked ? 'Remove from my day' : m.full ? `You have ${MAX_PLAN}. Remove one first` : 'Add to my day'}
                </button>
              </details>
            );
          })}
        </div>
      </section>

      <section className="sum-section">
        <div className="sum-head"><h2>Skip these</h2></div>
        <dl className="sum-card mx-skip">
          {skip.map(([what, why]) => <div key={what}><dt>{what}</dt><dd>{why}</dd></div>)}
        </dl>
      </section>
      <p className="mx-fine">General information, not medical advice.</p>
    </main>
  );
}
