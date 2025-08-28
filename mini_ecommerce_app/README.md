<!-- # mini_ecommerce_app

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference. --> -->

Mini E-commerce App
A simple e-commerce application built with Flutter, a Node.js backend for payment processing, and Firebase for authentication and database management, StripeApi and Provider for state management.

Project Architecture & Design Decisions
This project uses a client-server architecture. The Flutter app acts as the front-end client, handling the user interface, state management, and interaction with Firebase services. The Node.js backend is a simple serverless function dedicated to securely processing payments with Stripe.

The decision to use a separate backend for Stripe payments is a critical security measure. Directly handling Stripe transactions from the Flutter app would expose your Stripe secret key to the client, creating a major security vulnerability. By using a Firebase Cloud Function, the secret key is kept secure on the server, and the Flutter app only communicates with this trusted, secure endpoint.

The app uses Firebase for several key functions:

Authentication: For user sign-up and login.

Firestore: As a NoSQL database to store product information and user data.

Cloud Functions: To host the secure, serverless Node.js backend for Stripe.


Features
User Authentication: Supports Google Sign-In and email/password.

Product Management: Fetches and displays products from Firestore.

Shopping Cart: Add, remove, and update product quantities.

User Profile: View and update user information.

Product Search: Filter products by name.

Map Screen : user location and near stores

Push notification : messaging_services uses Firebase Massaging

Payment : StripeApi, Node.js, Firebase Cloud Function.


Getting Started
Prerequisites
Flutter SDK (version 3.0.0 or higher)

Node.js & npm (version 18 or higher)

Firebase CLI

A Firebase Project with the Blaze (pay-as-you-go) plan enabled for Cloud Functions.

A Stripe Account with test API keys.

Setup Instructions
1. Clone the repository:

git clone https://your-repository-url.git
cd mini_ecommerce_app

2. Firebase Configuration:

Go to the Firebase Console and create a new project.

Enable Firebase Authentication (Email/Password and Google Sign-In).

Enable Cloud Firestore.

Add an Android and/or iOS app to your Firebase project. Follow the instructions to download and place the google-services.json and GoogleService-Info.plist files in their correct locations.

Upgrade your project to the Blaze plan to enable Cloud Functions.

3. Stripe Configuration:

Get your test Stripe secret key.

Navigate to the backend_stripe_ecommerce/functions directory.

Open index.js and replace "YOUR_STRIPE_SECRET_KEY" with your actual secret key.

4. Flutter App Setup:

Navigate to the Flutter app's root directory.

Install dependencies:

flutter pub get

Run the code generator for JSON serialization:

flutter pub run build_runner build

5. Node.js Backend Setup & Deployment:

Navigate to the backend_stripe_ecommerce/functions directory.

Install the Node.js dependencies:

npm install

Deploy the Firebase Cloud Function:

firebase deploy --only functions

Note the HTTPS URL of the deployed function from the terminal output. You will need to use this URL in your Flutter app's payment logic.

6. Final Flutter App Configuration:

Find the part of your Flutter code that calls the Stripe payment function (likely in a payment service file).

Update the URL in your http request to the URL you obtained in the previous step.

7. Run the App:

From the root of the Flutter project, run the app:

flutter run




Requirements::
--All the code for frontend, backend (flutter,nodejs,firebase,stripe) are successfully completed.
--For Google SignIn , we need SHA1 value finger print for firebase.
    To get this SHA1 value, we need keytool, JAVA, JDK file. But due to memory issues in my laptop unable to install this JDK file. 
--For profile page details and Images uses the database Firebase storage.
 And for the Push notifications using Firebase Messaging.
 The server(nodejs) i created for Stripe Api is need to be deploy. For that I am using Firebase cloud Function. This all requires Blaze plan of Firebaze which is not for free.
I am using Firebase Spark free plan is sufficient for many Firebase Services,but for these all just need to do upgrade Firebase, then by running this code , we can explore the full app.
--For google map need google map api key.
--After the deployment is successful(nodejs to firebase function), This is the public URL you will use to replace 'YOUR_BACKEND_URL' in your Flutter app's payment_service.dart file.
--For auth_notifier google signIn feature, update and get googl-service-json file with SHA1 value for enable finger print. 

--Add your Stripe api key in index.js file.


Attaching application's screen recording and related screen shots.  




















