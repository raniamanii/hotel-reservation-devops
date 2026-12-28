const { startServer } = require('./grpc/server');
const { startConsumer } = require('./kafka/consumer');
let ready = false;

// Endpoint de santé HTTP pour Docker et Kubernetes
require('http').createServer((req, res) => {
  const ok = ready && req.url === '/health';
  res.writeHead(ok ? 200 : 503);
  res.end(ok ? 'OK' : 'NOT READY');
}).listen(process.env.HEALTH_PORT || 8083);

async function retry(fn) {
  for (;;) {
    try { return await fn(); }
    catch (err) {
      console.warn('⚠️  Kafka non disponible, nouvel essai dans 5 s:', err.message);
      await new Promise(r => setTimeout(r, 5000));
    }
  }
}

async function main() {
  console.log('🚀 Démarrage de MS-Notifications...');
  await startServer();
  ready = true;
  await retry(startConsumer);
}

main().catch(err => { console.error(err); process.exit(1); });
