importScripts('https://www.gstatic.com/firebasejs/10.7.1/firebase-app-compat.js');
importScripts('https://www.gstatic.com/firebasejs/10.7.1/firebase-messaging-compat.js');

firebase.initializeApp({
  apiKey: "AIzaSyBnOXSZl8lL0Fqhl7AysJ-rk9eW8S_wU_4",
    authDomain: "gocab-a8627.firebaseapp.com",
    projectId: "gocab-a8627",
    storageBucket: "gocab-a8627.appspot.com",
    messagingSenderId: "85844481125",
    appId: "1:85844481125:web:390f1f6c53606dd8b1a28c",
    measurementId: "G-1K44SYE7XK"
});

const messaging = firebase.messaging();

messaging.onBackgroundMessage((payload) => {

  const data = payload.data || {};
  const notification = payload.notification || {};

  const title = data.title || notification.title || "RWP";
  const body  = data.body  || notification.body  || "";

  self.registration.showNotification(title, {
    body: body,
    icon: '/icons/favicon-96x96.png',
    data: data
  });

});

self.addEventListener('notificationclick', function(event) {

  event.notification.close();

  const data = event.notification.data || {};
  const params = new URLSearchParams(data).toString();

  event.waitUntil(
    clients.matchAll({ type: 'window', includeUncontrolled: true })
    .then(function(clientList) {

      if (clientList.length > 0) {
        return clientList[0].focus();
      }

      return clients.openWindow('/?' + params);
    })
  );
});