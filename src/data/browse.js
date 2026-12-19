// One list of Browse categories and pinnable metrics. Mirror in Swift (ios/) so the platforms do not drift.
// `cat` picks the colour (.cat-* in index.css) and the glyph (components/CatIcon.jsx). One colour per category, as in Apple Health.
export const BROWSE = [
  { title: 'Medications', cat: 'meds', items: [['Library', '/substances'], ['Interactions', '/interactions'], ['Supplements', '/supplements'], ['Routine', '/routine']] },
  { title: 'Vitals', cat: 'heart', items: [['Biometrics', '/biometrics'], ['Insights', '/insights']] },
  { title: 'Health records', cat: 'labs', items: [['Lab results', '/lab-results']] },
  { title: 'Body', cat: 'body', items: [['Body maps and points', '/body'], ['Symptom finder', '/symptom-finder'], ['Sessions', '/sessions']] },
];

// key: [label, unit, link, category]
export const PINNABLE = {
  heartRate: ['Heart Rate', 'bpm', '/biometrics', 'heart'],
  sleep: ['Sleep', 'hr', '/biometrics', 'sleep'],
  steps: ['Steps', 'steps', '/biometrics', 'activity'],
  activeEnergy: ['Active Energy', 'kcal', '/biometrics', 'activity'],
  exerciseMin: ['Exercise', 'min', '/biometrics', 'activity'],
  hrv: ['HRV', 'ms', '/biometrics', 'heart'],
  bloodOxygen: ['Blood Oxygen', '%', '/biometrics', 'oxygen'],
  weight: ['Weight', 'lbs', '/biometrics', 'body'],
  water: ['Water', 'oz', '/biometrics', 'water'],
  mindfulness: ['Mindfulness', 'min', '/biometrics', 'mind'],
};
export const DEFAULT_PINS = ['heartRate', 'sleep', 'steps'];
