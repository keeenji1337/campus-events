const sdk = 'https://www.gstatic.com/firebasejs/13.3.0/'; // адрес библиотек Firebase

self.addEventListener('notificationclick', (event) => {                             // нажали на уведомление
  event.stopImmediatePropagation();                                                 // стандартную реакцию отключаем
  event.notification.close();                                                       // убираем уведомление
  const raw = event.notification.data || {};                                        // данные уведомления
  const data = raw.FCM_MSG ? raw.FCM_MSG.data || {} : raw;                          // формат Firebase или наш
  const url = data.eventId ? '/?eventId=' + encodeURIComponent(data.eventId) : '/'; // куда перейти
  event.waitUntil(open(url, !!data.eventId));                                       // открываем приложение
});                                                                                 // конец addEventListener

async function open(url, move) {                                                      // открытие приложения
  const tabs = await clients.matchAll({ type: 'window', includeUncontrolled: true }); // открытые вкладки
  if (!tabs.length) return clients.openWindow(url);                                   // вкладок нет — новая
  await tabs[0].focus();                                                              // показываем вкладку
  if (!move) return;                                                                  // переходить некуда
  return tabs[0].navigate(url).catch(() => clients.openWindow(url));                  // открываем мероприятие
}                                                                                     // конец open

importScripts(sdk + 'firebase-app-compat.js', sdk + 'firebase-messaging-compat.js'); // подключаем Firebase

firebase.initializeApp({                              // публичные настройки проекта
  apiKey: 'AIzaSyA0Pd3NJqZWy2tWGWvc7IBEK5Yt-rk_Hls',  // публичный ключ API
  appId: '1:260795843960:web:6f55a18e8e21888675748d', // номер web-приложения
  messagingSenderId: '260795843960',                  // отправитель уведомлений
  projectId: 'campus-events-23bce',                   // имя проекта
});                                                   // конец initializeApp

firebase.messaging(); // фоновые уведомления покажет сам Firebase
