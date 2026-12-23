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
    <img className="splash-mark" src="/icon.svg" alt="Comfrey" />
      <div className="splash-name" aria-hidden="true">Comfrey</div>
    </div>
  );
}
