importScripts("https://www.gstatic.com/firebasejs/8.10.1/firebase-app.js");
importScripts("https://www.gstatic.com/firebasejs/8.10.1/firebase-messaging.js");

firebase.initializeApp({
  apiKey: "AIzaSyBrkfjoU1rI3D9DZn5NoGe_iO83VmZg69Y",
  authDomain: "centerpty-a4ff1.firebaseapp.com",
  databaseURL: "https://centerpty-a4ff1-default-rtdb.firebaseio.com",
  projectId: "centerpty-a4ff1",
  storageBucket: "centerpty-a4ff1.firebasestorage.app",
  messagingSenderId: "702193467222",
  appId: "1:702193467222:web:cf07e33c8d031b376660f7",
  measurementId: "G-0696CQYEZN"
});

const messaging = firebase.messaging();

messaging.setBackgroundMessageHandler(function (payload) {
    const promiseChain = clients
        .matchAll({
            type: "window",
            includeUncontrolled: true
        })
        .then(windowClients => {
            for (let i = 0; i < windowClients.length; i++) {
                const windowClient = windowClients[i];
                windowClient.postMessage(payload);
            }
        })
        .then(() => {
            const title = payload.notification.title;
            const options = {
                body: payload.notification.score
              };
            return registration.showNotification(title, options);
        });
    return promiseChain;
});
self.addEventListener('notificationclick', function (event) {
    console.log('notification received: ', event)
});