import { useId } from 'react';
import { bodySystemColors } from '../data/reflexology';

// One reflexology drawing: a foot or a hand, with a zone to press for each name.
export default function BodyMap({ shape, zones, selected, onSelect, label }) {
  const clip = useId();
  const pick = (id) => onSelect(id === selected ? null : id);
  return (
    <svg viewBox={shape.view} className="body-map" role="group" aria-label={label}>
      <clipPath id={clip}><path d={shape.clip} /></clipPath>
      {shape.outline.map((d) => <path key={d} d={d} className="bm-skin" />)}
      <g clipPath={`url(#${clip})`}>
        {zones.map((z) => (
          <path key={z.id} d={shape.zones[z.id].d} fill={bodySystemColors[z.system]} className={`bm-zone${z.id === selected ? ' on' : ''}`}
            role="button" tabIndex={0} aria-pressed={z.id === selected} aria-label={z.name} onClick={() => pick(z.id)}
            onKeyDown={(e) => { if (e.key === 'Enter' || e.key === ' ') { e.preventDefault(); pick(z.id); } }} />
        ))}
      </g>
      <g aria-hidden="true">
        {zones.map((z) => {
          const { at: [x, y], from } = shape.zones[z.id];
          return (
            <g key={z.id} className="bm-name" onClick={() => pick(z.id)}>
              {from && <line x1={x} y1={y + (from[1] < y ? -8 : 2)} x2={from[0]} y2={from[1]} />}
              <text x={x} y={y} textAnchor="middle">{z.name}</text>
            </g>
          );
        })}
      </g>
    </svg>
  );
}
