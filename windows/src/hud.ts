import { mount } from 'svelte';
import Hud from './Hud.svelte';
import { loadLanguage, reportError } from './kay.svelte';
import './hud.css';

window.addEventListener('error', (event) => reportError(event.error ?? event.message));
window.addEventListener('unhandledrejection', (event) => reportError(event.reason));

const target = document.getElementById('app') ?? document.body;

async function boot() {
  try {
    await loadLanguage();
  } catch (error) {
    reportError(error);
  }
  mount(Hud, { target });
}

void boot();
