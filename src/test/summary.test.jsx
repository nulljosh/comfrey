import { describe, it, expect, beforeEach, vi } from 'vitest';
import { render, screen, fireEvent, act } from '@testing-library/react';
import { MemoryRouter } from 'react-router-dom';
import HealthSummary from '../pages/HealthSummary';
import { dayKey, minuteKey } from '../utils/date';
import Splash, { SPLASH_MS } from '../components/Splash';

const show = () => render(<MemoryRouter><HealthSummary /></MemoryRouter>);
const dose = i => ({ id: `d${i}`, substanceId: 'caffeine', dose: 100 + i, unit: 'mg', route: 'oral', timestamp: new Date(Date.now() - i * 3600e3).toISOString(), notes: '' });

describe('Summary', () => {
  beforeEach(() => localStorage.clear());

  it('shows five doses, then all of them', () => {
    localStorage.setItem('dose:log', JSON.stringify([0, 1, 2, 3, 4, 5, 6].map(dose)));
    show();
    expect(screen.getAllByLabelText('Delete entry')).toHaveLength(5);
    fireEvent.click(screen.getByText('Show all 7 doses'));
    expect(screen.getAllByLabelText('Delete entry')).toHaveLength(7);
    expect(screen.queryByText(/Show all 7/)).toBeNull();
  });

  it('gives a pinned metric its latest value and no made-up number when empty', () => {
    localStorage.setItem('dose:biometrics', JSON.stringify([
      { id: 'a', date: '2026-01-02', metrics: { steps: 8000 } },
      { id: 'b', date: '2026-01-01', metrics: { steps: 4000 } },
    ]));
    show();
    expect(screen.getByText((8000).toLocaleString())).toBeTruthy();
    expect(screen.getAllByText('No data')).toHaveLength(2);
  });
});

describe('Splash', () => {
  it('leaves on its own, and stays while the session loads', () => {
    vi.useFakeTimers();
    const { rerender } = render(<Splash hold />);
    act(() => vi.advanceTimersByTime(SPLASH_MS * 5));
    expect(screen.getByTestId('splash')).toBeTruthy();
    rerender(<Splash />);
    act(() => vi.advanceTimersByTime(SPLASH_MS));
    act(() => vi.advanceTimersByTime(400));
    expect(screen.queryByTestId('splash')).toBeNull();
    vi.useRealTimers();
  });
});

describe('local dates', () => {
  it('an evening is still today', () => {
    const evening = new Date(2026, 11, 18, 23, 5);
    expect(dayKey(evening)).toBe('2026-12-18');
    expect(minuteKey(evening)).toBe('2026-12-18T23:05');
  });
});
