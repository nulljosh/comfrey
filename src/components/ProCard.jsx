// What Pro adds, where it would appear. Safety features never sit behind this card.
export default function ProCard({ pro }) {
  if (pro.loading || pro.isPro) return null;
  return (
    <section className="card" style={{ marginBottom: 28 }} aria-label="Comfrey Pro">
      <div style={{ fontSize: '1.1rem', fontWeight: 700, marginBottom: 6 }}>See your patterns with Comfrey Pro</div>
      <p style={{ color: 'var(--text-secondary)', margin: '0 0 16px' }}>
        When you log, what you take most, and a chart for every lab marker.
        Logging, the interaction checker, tolerance and flagged results stay free.
      </p>
      <div style={{ display: 'flex', flexWrap: 'wrap', gap: 12 }}>
        <button className="btn-primary" disabled={pro.busy} onClick={() => pro.buy('yearly')}>$14.99 a year</button>
        <button className="btn-secondary" disabled={pro.busy} onClick={() => pro.buy('monthly')}>$1.99 a month</button>
      </div>
      <p style={{ color: 'var(--text-secondary)', fontSize: '0.78rem', margin: '12px 0 0' }}>
        {pro.trial ? 'Free for 3 days, then renews until you cancel.' : 'Renews until you cancel.'} Prices in US dollars.{' '}
        <a href="/tos.html">Terms</a> and <a href="/privacy.html">privacy</a>.
      </p>
      {pro.error && <p role="alert" style={{ color: 'var(--danger)', margin: '12px 0 0' }}>{pro.error}</p>}
    </section>
  );
}
