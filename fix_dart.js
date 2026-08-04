const fs = require('fs');
const path = require('path');

function fixFile(filePath) {
    if (!fs.existsSync(filePath)) return;
    let content = fs.readFileSync(filePath, 'utf8');
    
    // If it starts with a quote, it might be JSON stringified
    while (content.startsWith('"') && content.endsWith('"')) {
        try {
            content = JSON.parse(content);
        } catch(e) {
            break;
        }
    }
    
    // Sometimes it's still a string with literal 

    if (content.includes('\
')) {
        // try to unescape literal 

        content = content.replace(/\
/g, '
').replace(/\"/g, '"');
    }
    
    fs.writeFileSync(filePath, content);
}

function walk(dir) {
    if (!fs.existsSync(dir)) return;
    const list = fs.readdirSync(dir);
    for (const file of list) {
        const full = path.join(dir, file);
        if (fs.statSync(full).isDirectory()) {
            walk(full);
        } else {
            fixFile(full);
        }
    }
}

walk('d:\\andx\\andx\\lib');
walk('d:\\andx\\src');
console.log('Fixed files encoding!');
