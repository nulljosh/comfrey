import { useState, useEffect } from 'react';

export const SPLASH_MS = 1300;

// The opening screen before sign-in. `hold` keeps it up while the session loads; otherwise it plays once and leaves.
// A tap skips it. With Reduce Motion on it never covers the sign-in form.
export default function Splash({ hold = false }) {
  const still = typeof matchMedia === 'function' && matchMedia('(prefers-reduced-motion: reduce)').matches;
  const [stage, setStage] = useState(!hold && still ? 'gone' : 'in');
  useEffect(() => {
    if (hold || stage === 'gone') return;
    const t = setTimeout(() => setStage(stage === 'in' ? 'out' : 'gone'), stage === 'in' ? SPLASH_MS : 350);
    return () => clearTimeout(t);
  }, [hold, stage]);
  if (stage === 'gone') return null;
  return (
    <div className={`splash${stage === 'out' ? ' splash-out' : ''}`} onClick={() => !hold && setStage('out')} data-testid="splash">
      <svg className="splash-mark" viewBox="0 0 1024 1024" role="img" aria-label="Machaon">
        <g transform="translate(7 24)" stroke="currentColor" fill="none" strokeWidth="72" strokeLinecap="round" strokeLinejoin="round">
          <path pathLength="1" d="M246 226 Q290 252 290 310 V400 A110 110 0 0 0 510 400 V310 Q510 252 554 226" />
          <path pathLength="1" d="M400 510 V600 A150 150 0 0 0 700 600 V540" />
          <circle pathLength="1" cx="700" cy="450" r="64" />
        </g>
      </svg>
      <div className="splash-name" aria-hidden="true">Machaon</div>
    </div>
  );
}
