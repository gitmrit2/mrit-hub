const newman = require('newman');

newman.run({
    collection: './Leave-Management-Complete.postman_collection.json',
    reporters: ['cli', 'html'],
    reporter: {
        html: {
            export: './test-results.html'
        }
    },
    iterationCount: 1,
    bail: false
}, function (err) {
    if (err) { 
        console.error('Collection run failed:', err);
        process.exit(1);
    }
    console.log('Collection run complete!');
});