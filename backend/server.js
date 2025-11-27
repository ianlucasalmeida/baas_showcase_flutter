const express = require('express');
const cors = require('cors'); // Necessário para permitir chamadas do app
const app = express();
const port = 3000;

app.use(cors());
app.use(express.json());

app.get('/api/hello', (req, res) => {
  console.log('Recebida requisição GET em /api/hello');
  res.json({ message: 'Olá do Backend Customizado Node.js!' });
});

app.listen(port, () => {
  console.log(`Servidor rodando em http://localhost:${port}`);
  console.log('Lembre-se de usar seu IP local no app Flutter (ex: http://192.168.1.10:3000)');
});