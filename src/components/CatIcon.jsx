// One filled glyph per health category, in the category's colour. The colour comes from .cat-* in index.css.
const PATHS = {
  heart: 'M12 21l-8.2-8C1.6 10.8 1.6 7.2 3.8 5.1s5.6-2 7.7.2l.5.6.5-.6c2.1-2.2 5.5-2.3 7.7-.2s2.2 5.7 0 7.9z',
  sleep: 'M3 6a1 1 0 0 1 2 0v7h16a1 1 0 0 1 1 1v5a1 1 0 0 1-2 0v-2H5v2a1 1 0 0 1-2 0zM9.5 11.5a2.3 2.3 0 1 1-4.6 0h4.6zM11 12V9a1 1 0 0 1 1-1h6a4 4 0 0 1 4 4z',
  activity: 'M13.5 2.5c.6 3.4-1 5-2.6 6.9-.9-.7-1.3-1.6-1.3-2.7C6.8 8.7 5 11.3 5 14.5a7 7 0 0 0 14 0c0-4.8-2.6-8.6-5.5-12z',
  oxygen: 'M12 2.5c3.6 4.3 6.5 7.8 6.5 11.7a6.5 6.5 0 0 1-13 0C5.5 10.3 8.4 6.8 12 2.5z',
  water: 'M5 3h14l-1.8 17.2a2 2 0 0 1-2 1.8H8.8a2 2 0 0 1-2-1.8z',
  body: 'M12 6.5a2.3 2.3 0 1 0 0-4.6 2.3 2.3 0 0 0 0 4.6zM4.5 8.5c5 1.3 10 1.3 15 0a1 1 0 0 1 .5 1.9L15 11.8V21a1.2 1.2 0 0 1-2.3.4L12 17l-.7 4.4A1.2 1.2 0 0 1 9 21v-9.2l-5-1.4a1 1 0 0 1 .5-1.9z',
  mind: 'M12 3c2 2.5 3 5 3 7.5 1.8-1.7 4-2.5 7-2.5 0 7-4 11.5-10 11.5S2 15 2 8c3 0 5.2.8 7 2.5C9 8 10 5.5 12 3z',
  meds: 'M10.3 20.9a5.1 5.1 0 0 1-7.2-7.2l3.8-3.8 7.2 7.2zM8.3 8.5l5.4-5.4a5.1 5.1 0 0 1 7.2 7.2l-5.4 5.4z',
  labs: 'M9 2h6a1 1 0 0 1 0 2v5.2l5.2 9A2.5 2.5 0 0 1 18 22H6a2.5 2.5 0 0 1-2.2-3.8L9 9.2V4a1 1 0 0 1 0-2z',
};

export default function CatIcon({ cat, size = 18 }) {
  return (
    <svg className={`cat-icon cat-${cat}`} width={size} height={size} viewBox="0 0 24 24" fill="currentColor" aria-hidden="true">
      <path d={PATHS[cat]} />
    </svg>
  );
}
