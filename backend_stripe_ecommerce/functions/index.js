const functions = require("firebase-functions");




// This is the HTTPS function your Flutter app will call
exports.createPaymentIntent = functions.https.onRequest(async (req, res) => {
  // You must enable CORS for your Flutter app to access this function
  res.set("Access-Control-Allow-Origin", "*");
  res.set("Access-Control-Allow-Methods", "GET, POST, OPTIONS");
  res.set("Access-Control-Allow-Headers", "Content-Type");

  // Handle preflight requests
  if (req.method === "OPTIONS") {
    res.status(204).send("");
    return;
  }

  // Read the amount from the request body
  const {amount} = req.body;

  try {
    const paymentIntent = await stripe.paymentIntents.create({
      amount: amount,
      currency: "usd",
    });
    res.json({clientSecret: paymentIntent.client_secret});
  } catch (error) {
    console.error("Error creating payment intent:", error);
    res.status(500).json({error: error.message});
  }
});
