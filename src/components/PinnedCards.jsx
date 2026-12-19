import { useState } from 'react';
import { useBiometrics } from '../hooks/useBiometrics';
import CatIcon from './CatIcon';
import SummaryCard, { Bars } from './SummaryCard';
import { PINNABLE, DEFAULT_PINS } from '../data/browse';

const KEY = 'dose:pinned';
function loadPins() {
  try { const p = JSON.parse(localStorage.getItem(KEY)); if (Array.isArray(p)) return p.filter(k => PINNABLE[k]); } catch { /* none */ }
  return DEFAULT_PINS;
}

export default function PinnedCards() {
  const { entries } = useBiometrics();
  const [pins, setPins] = useState(loadPins);
  const [editing, setEditing] = useState(false);

  function toggle(k) {
    const next = pins.includes(k) ? pins.filter(p => p !== k) : [...pins, k];
    setPins(next);
    try { localStorage.setItem(KEY, JSON.stringify(next)); } catch { /* ignore */ }
  }

  const sorted = [...entries].sort((a, b) => a.date.localeCompare(b.date));
  const series = k => sorted.filter(e => e.metrics?.[k] != null).map(e => ({ d: e.date, v: Number(e.metrics[k]) }));

  return (
    <section className="sum-section">
      <div className="sum-head">
        <h2>Pinned</h2>
        <button type="button" onClick={() => setEditing(e => !e)}>{editing ? 'Done' : 'Edit'}</button>
      </div>
      {editing ? (
        <div className="sum-card">
          {Object.entries(PINNABLE).map(([k, [label, , , cat]]) => (
            <label key={k} className="sum-pin">
              <span className={`sum-name cat-${cat}`}><CatIcon cat={cat} />{label}</span>
              <input type="checkbox" checked={pins.includes(k)} onChange={() => toggle(k)} />
            </label>
          ))}
        </div>
      ) : pins.length === 0 ? (
        <div className="sum-card sum-note">Tap Edit to pin a metric.</div>
      ) : pins.map(k => {
        const [label, unit, to, cat] = PINNABLE[k];
        const s = series(k), last = s[s.length - 1];
        return (
          <SummaryCard key={k} cat={cat} label={label} to={to}
            when={last && new Date(last.d + 'T12:00').toLocaleDateString(undefined, { month: 'short', day: 'numeric' })}
            value={last ? last.v.toLocaleString() : 'No data'} unit={last && unit}
            chart={<Bars cat={cat} values={s.slice(-7).map(x => x.v)} />} />
        );
      })}
    </section>
  );
}
