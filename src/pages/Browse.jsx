import { Link } from 'react-router-dom';
import CatIcon from '../components/CatIcon';
import { BROWSE } from '../data/browse';

export default function Browse() {
  return (
    <main className="page summary">
      <h1 className="sum-title">Browse</h1>
      {BROWSE.map(({ title, cat, items }) => (
        <section key={title} className="sum-section">
          <div className="sum-head"><h2>{title}</h2></div>
          <div className="sum-list">
            {items.map(([label, to]) => (
              <Link key={to} to={to} className="browse-row">
                <CatIcon cat={cat} size={22} />{label}<span aria-hidden="true">&rsaquo;</span>
              </Link>
            ))}
          </div>
        </section>
      ))}
    </main>
  );
}
