try {
    const auth = require('./controllers/authController');
    console.log('Auth Keys:', Object.keys(auth));

    const service = require('./controllers/serviceController');
    console.log('Service Keys:', Object.keys(service));

    const booking = require('./controllers/bookingController');
    console.log('Booking Keys:', Object.keys(booking));

    const authMiddleware = require('./middleware/authMiddleware');
    console.log('AuthMiddleware Keys:', Object.keys(authMiddleware));
} catch (e) {
    console.error(e);
}
