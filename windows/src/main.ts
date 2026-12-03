import { mount } from 'svelte';
import App from './App.svelte';
import { connect, reportError } from './kay.svelte';
import './app.css';

window.addEventListener('error', (event) => reportError(event.error ?? event.message));
window.addEventListener('unhandledrejection', (event) => reportError(event.reason));

const target = document.getElementById('app') ?? document.body;

async function boot() {
  let lastError: unknown;
  for (let attempt = 0; attempt < 5; attempt++) {
    try {
      await connect();
      target.replaceChildren();
      mount(App, { target });
      return;
    } catch (error) {
      lastError = error;
      if (attempt < 4) await new Promise((r) => setTimeout(r, 150));
    }
  }
  reportError(lastError);
  renderFailure(lastError);
}

function renderFailure(error: unknown) {
  const box = document.createElement('div');
  box.className = 'boot-error';
  const title = document.createElement('h2');
  title.textContent = "Kay couldn't load its window";
  const detail = document.createElement('pre');
  detail.textContent = error instanceof Error ? error.message : String(error);
  const retry = document.createElement('button');
  retry.className = 'primary';
  retry.textContent = 'Retry';
  retry.onclick = () => void boot();
  box.append(title, detail, retry);
  target.replaceChildren(box);
}

void boot();
