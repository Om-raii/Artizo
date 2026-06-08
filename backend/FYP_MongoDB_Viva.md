# 🛡️ FYP Viva Guide: MongoDB & Backend Integration

This guide is prepared to help you demonstrate your database integration to the FYP panel confidently.

## 1. How MongoDB is Connected
- **Technology:** We use **Mongoose**, which is an ODM (Object Data Modeling) library for MongoDB and Node.js.
- **Connection Logic:** The connection is established in `server.js` using `mongoose.connect()`.
- **Security:** We use an environment variable (`MONGO_URI`) stored in a `.env` file to hide the database credentials from the source code.
- **Local Database:** The project currently uses a local MongoDB instance running at `mongodb://127.0.0.1:27017/artizo`.

## 2. Collections (Tables) Used
We have three main collections that show complex relationships:
1.  **Users:** Stores account details (Customer, Provider, Admin), credentials (hashed with bcrypt), and profile verification status.
2.  **Services:** Stores service offerings. Each service has a `provider` field which is a Reference (ObjectId) to the **Users** collection.
3.  **Bookings:** Stores the transactions. It has References to:
    -   `user`: Who is booking?
    -   `service`: Which service is being booked?
    -   `provider`: Who is the service provider?

## 3. How Data is Stored and Retrieved
- **Storing:** When a user signs up or creates a service, we use `Model.create()` or `new Model().save()`.
- **Retrieving:** We use `Model.find()` to fetch data.
- **Relationships (JOINs):** Since MongoDB is NoSQL, we use the `.populate()` method in Mongoose to perform "lookup" operations, allowing us to see the User's name inside a Booking record.

## 4. Why MongoDB was Selected
- **JSON-like Structure:** MongoDB stores data in BSON (Binary JSON), which matches exactly how data is handled in the Flutter app and Node.js backend.
- **Flexibility (Schema-less):** As an FYP project, requirements can change. MongoDB allows us to add new fields (like "profilePicture" or "location") without complex migrations.
- **Scalability:** It is designed for high performance and horizontal scaling.

---

## 🚀 Presentation Demo Flow

### Step A: Show the Connection
1.  Open the backend terminal.
2.  Start the server: `npm run dev`.
3.  **Point out:** "Look at the console. It clearly shows **DATABASE STATUS: MongoDB Connected!**"

### Step B: The Database Seeder (Instant Data)
1.  Run the seeder: `node seed.js` in the backend folder.
2.  **Say:** "I have a seeder script that populates the database with sample Users, Services, and Bookings instantly."

### Step C: The "JSON Visualization" Route
1.  Open your browser and go to: `http://localhost:5000/api/admin/demo`
2.  **Show the Panel:** "This custom API route fetches everything from the database and shows the relationships between Users, Services, and Bookings in raw JSON format."

### Step D: Live CRUD Operation
1.  Perform a Signup or Create Service in the Flutter app.
2.  **Show the Terminal:** "Notice the live logs: **[MONGODB] New User Saved**. This proves the backend is talking to the database in real-time."
