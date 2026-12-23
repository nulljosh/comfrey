import { describe, it, expect, beforeEach } from 'vitest';
import { render, screen, fireEvent } from '@testing-library/react';
import { MemoryRouter } from 'react-router-dom';
import Maxxing from '../pages/Maxxing';
import { TRACKS, EVIDENCE, MAX_PLAN } from '../data/maxxing';
import { loadMaxxing } from '../hooks/useMaxxing';
import { dayKey } from '../utils/date';

const show = (track) => render(<MemoryRouter><Maxxing track={track} /></MemoryRouter>);
beforeEach(() => localStorage.clear());

describe('maxxing', () => {
  it('every habit is complete, with an id used once', () => {
    const all = Object.values(TRACKS).flatMap((t) => t.habits);
    expect(new Set(all.map((h) => h.id)).size).toBe(all.length);
    for (const h of all) { expect(EVIDENCE[h.evidence]).toBeTruthy(); expect(h.steps.length).toBeGreaterThan(1); expect(h.area && h.title && h.summary && h.note && h.effort).toBeTruthy(); }
    for (const t of Object.values(TRACKS)) for (const id of t.starter) expect(t.habits.some((h) => h.id === id)).toBe(true);
  });
  it('a tick is saved for today and survives a reload', () => {
    const { unmount } = show('life');
    fireEvent.click(screen.getByRole('checkbox', { name: /Message one friend/ }));
    unmount(); show('life');
    expect(screen.getByRole('checkbox', { name: /Message one friend/ }).getAttribute('aria-checked')).toBe('true');
    expect(loadMaxxing().done[dayKey()].friend).toBe(true);
  });
  it('stops at the most habits a day can hold', () => {
    show('looks');
    for (let i = TRACKS.looks.starter.length; i < MAX_PLAN; i++) fireEvent.click(screen.getAllByText('Add to my day')[0]);
    expect(loadMaxxing().plan.looks.length).toBe(MAX_PLAN);
    expect(screen.queryByText('Add to my day')).toBeNull();
  });
  it('keeps ticks made on the old Facemaxxing page', () => {
    localStorage.setItem('dose:facemaxxing:checked', JSON.stringify({ [dayKey()]: { skincare: true } }));
    show('looks');
    expect(screen.getByRole('checkbox', { name: /Three-step skincare/ }).getAttribute('aria-checked')).toBe('true');
  });
});
