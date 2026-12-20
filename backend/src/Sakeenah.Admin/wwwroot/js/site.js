'use strict';
// Live notification preview
const show = el => document.querySelectorAll(`[data-show="${el.dataset.preview}"]`).forEach(t => {
  t.textContent = el.value || t.dataset.empty || '';
});
document.querySelectorAll('[data-preview]').forEach(el => { show(el); el.addEventListener('input', () => show(el)); });

document.querySelectorAll('form[data-confirm]').forEach(f => f.addEventListener('submit', e => {
  if (!confirm(f.dataset.confirm)) e.preventDefault();
}));
// A second click cannot post the same form twice
document.querySelectorAll('form[method=post]').forEach(f => f.addEventListener('submit', e => {
  if (!e.defaultPrevented) setTimeout(() => f.querySelectorAll('button').forEach(b => { b.disabled = true; }));
}));
// Show only the fields that the chosen schedule type uses
const type = document.getElementById('ScheduleType');
if (type) {
  const sync = () => document.querySelectorAll('[data-for]').forEach(x => { x.hidden = !x.dataset.for.split(' ').includes(type.value); });
  type.addEventListener('change', sync);
  sync();
}
document.querySelectorAll('[data-set-interval]').forEach(b => b.addEventListener('click', () => {
  const i = document.querySelector('[name=IntervalMinutes], [name=DefaultIntervalMinutes]');
  i.value = b.dataset.setInterval;
  i.focus();
}));
