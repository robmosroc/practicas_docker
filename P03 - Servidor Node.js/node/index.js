import express from 'express'

const app = express()


app.get('/', async (_req, res) => {
  console.log('listando... chanchitos...')
  //const animales = await Animal.find();
  return res.send('Hola robert')
})

app.get('/suma', async (req, res) => {
  const { num1, num2 } = req.query;

  const resultado = Number(num1) + Number(num2);

  return res.send(`El resultado de la suma es: ${resultado}`);
});

app.get('/resta', async (req, res) => {
  const { num1, num2 } = req.query;

  const resultado = Number(num1) - Number(num2);

  return res.send(`El resultado de la resta es: ${resultado}`);
});


app.listen(3000, () => console.log('listening...'))
