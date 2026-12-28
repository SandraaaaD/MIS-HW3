// Service worker за нотификации кога апликацијата е во позадина

self.addEventListener('install', () => self.skipWaiting());
self.addEventListener('activate', (event) => event.waitUntil(self.clients.claim()));

// клик на нотификација: ја отвора апликацијата на рандом рецепт
// (мора да биде пред importScripts за да се изврши пред Firebase)
self.addEventListener('notificationclick', (event) => {
  event.stopImmediatePropagation();
  event.notification.close();

  const url = new URL('./?random=1', self.location.href).href;
  event.waitUntil(openApp(url));
});

async function openApp(url) {
  const windows = await self.clients.matchAll({ type: 'window' });
  if (windows.length > 0) {
    await windows[0].focus();
    return windows[0].navigate(url);
  }
  return self.clients.openWindow(url);
}

importScripts('https://www.gstatic.com/firebasejs/13.5.1/firebase-app-compat.js');
importScripts('https://www.gstatic.com/firebasejs/13.5.1/firebase-messaging-compat.js');

const params = new URL(self.location.href).searchParams;
firebase.initializeApp({
  apiKey: params.get('apiKey'),
  projectId: params.get('projectId'),
  messagingSenderId: params.get('messagingSenderId'),
  appId: params.get('appId'),
});
firebase.messaging();
