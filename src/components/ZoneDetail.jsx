import { useState } from 'react';
import { bodySystemColors } from '../data/reflexology';

export default function ZoneDetail({ zone, onLogSession }) {
  const [logged, setLogged] = useState(false);
  if (!zone) return null;
  const rows = [['Where', zone.location], ['How', zone.technique], ['How long', zone.duration], ['People use it for', zone.benefits?.join(', ')]];
  return (
    <section className="sum-card zone-card">
      <h2><i style={{ background: bodySystemColors[zone.system] }} />{zone.name}</h2>
      <dl>{rows.filter(([, v]) => v).map(([k, v]) => <div key={k}><dt>{k}</dt><dd>{v}</dd></div>)}</dl>
      {zone.referral && <p className="zone-warn">{zone.referral}</p>}
      {onLogSession && (
        <button type="button" className="sum-log" disabled={logged} onClick={() => { onLogSession(zone); setLogged(true); }}>{logged ? 'Session saved' : 'Log session'}</button>
      )}
    </section>
  );
}
