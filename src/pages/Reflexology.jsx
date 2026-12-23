import { useEffect, useRef, useState } from 'react';
import { NavLink } from 'react-router-dom';
import { footZones, handZones } from '../data/reflexology';
import { FOOT, HAND } from '../data/bodyShapes';
import { useSessions } from '../context/SessionContext';
import BodyMap from '../components/BodyMap';
import ZoneDetail from '../components/ZoneDetail';

const PARTS = {
  foot: { shape: FOOT, zones: footZones, label: 'Foot, seen from below' },
  hand: { shape: HAND, zones: handZones, label: 'Palm of the hand' },
};

export default function Reflexology({ part }) {
  const [selected, setSelected] = useState(null);
  const { addSession } = useSessions();
  const detail = useRef(null);
  const { shape, zones, label } = PARTS[part];
  const zone = zones.find((z) => z.id === selected);
  useEffect(() => { if (selected) detail.current?.scrollIntoView?.({ block: 'nearest', behavior: matchMedia('(prefers-reduced-motion: reduce)').matches ? 'auto' : 'smooth' }); }, [selected]);

  return (
    <main className="page summary">
      <h1 className="sum-title">Reflexology</h1>
      <nav className="seg" aria-label="Body part"><NavLink to="/feet">Feet</NavLink><NavLink to="/hands">Hands</NavLink></nav>
      <div className="sum-card bm-card">
        <BodyMap shape={shape} zones={zones} selected={selected} onSelect={setSelected} label={label} />
        {!zone && <p className="bm-hint">Tap a zone to see where and how to press.</p>}
      </div>
      <div ref={detail} className="bm-detail" aria-live="polite">
        <ZoneDetail key={selected} zone={zone} onLogSession={(z) => addSession({ type: 'reflexology', zone: z.name, area: part, notes: '' })} />
      </div>
    </main>
  );
}
