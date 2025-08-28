// server.js
const express = require('express');
const stripe = require('stripe')('sk_test_51S117UC43a8GTWTlT5bTMiZ3M3IBEEDLtnXzIbGOUsq4QhKm4DyewRC7KOr7DNwTNuOYGOvSoRc4P8t3Oo7U2iwn00kuAZvxZH');
const app = express();

app.use(express.json());

app.post('/create-payment-intent', async (req, res) => {
  const { amount } = req.body;

  try {
    const paymentIntent = await stripe.paymentIntents.create({
      amount: amount,
      currency: 'usd',
    });

    res.json({ clientSecret: paymentIntent.client_secret });
  } catch (e) {
    res.status(500).json({ error: e.message });
  }
});

const port = 4242;
app.listen(port, () => console.log(`Server running on port ${port}`));