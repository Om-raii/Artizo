const fs = require('fs');

try {
    const data = fs.readFileSync('server.log', 'utf16le');
    const lines = data.split('\n');
    console.log("Read " + lines.length + " lines from server.log");

    const searchTerms = ["pass", "password", "gmail", "EMAIL_PASS", "omeshmalhi"];

    lines.forEach((line, index) => {
        searchTerms.forEach(term => {
            if (line.toLowerCase().includes(term.toLowerCase())) {
                console.log(`L${index + 1}: ${line.trim()}`);
            }
        });
    });
} catch (err) {
    console.error("Error reading log:", err.message);
}
