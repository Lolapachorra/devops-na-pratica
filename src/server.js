const { createApp } = require('./app');

const port = Number(process.env.PORT) || 3000;
const server = createApp().listen(port, () => console.log(`API rodando na porta ${port}`));

// Encerramento gracioso: o "docker stop" envia SIGTERM
process.on('SIGTERM', () => server.close(() => process.exit(0)));
