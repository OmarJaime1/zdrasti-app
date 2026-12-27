// Injected only into a packaged release. Never delay Flutter startup.
window.zdrastiReady = (async () => {
  if (!window.isSecureContext || !navigator.serviceWorker || !window.caches) return false;
  const url = new URL('offline-worker.js', document.baseURI);
  const registration = await navigator.serviceWorker.register(url, {updateViaCache:'none'});
  const worker = registration.active || registration.installing || registration.waiting;
  if (!worker || worker.scriptURL !== url.href) return false;
  if (worker.state !== 'activated') {
    await new Promise((resolve, reject) => {
      worker.addEventListener('statechange', () => {
        if (worker.state === 'activated') resolve();
        if (worker.state === 'redundant') reject(Error('Incomplete installation'));
      });
    });
  }
  const channel = new MessageChannel();
  return new Promise(resolve => {
    channel.port1.onmessage = ({data}) => {
      channel.port1.close();
      resolve(data === true);
    };
    worker.postMessage('verify', [channel.port2]);
  });
})().catch(() => false);
