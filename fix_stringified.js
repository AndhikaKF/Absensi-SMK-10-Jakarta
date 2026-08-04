const fs = require('fs');
const path = require('path');

function fixFile(filePath) {
    if (!fs.existsSync(filePath)) return;
    let content = fs.readFileSync(filePath, 'utf8');
    
    // Trim leading and trailing whitespace first
    content = content.trim();
    
    let changed = false;
    while (content.startsWith('"') && content.endsWith('"')) {
        try {
            content = JSON.parse(content);
            changed = true;
        } catch(e) {
            break;
        }
    }
    
    // Sometimes it's still a string with literal 

    if (content.includes('\
')) {
        content = content.replace(/\
/g, '
').replace(/\"/g, '"');
        changed = true;
    }
    
    if (changed) {
        fs.writeFileSync(filePath, content + '
');
        console.log('Fixed:', filePath);
    }
}

function walk(dir) {
    if (!fs.existsSync(dir)) return;
    const list = fs.readdirSync(dir);
    for (const file of list) {
        const full = path.join(dir, file);
        if (full.includes('node_modules') || full.includes('.git') || full.includes('build')) continue;
        
        if (fs.statSync(full).isDirectory()) {
            walk(full);
        } else {
            if (full.endsWith('.js') || full.endsWith('.dart') || full.endsWith('.json')) {
                fixFile(full);
            }
        }
    }
}

walk('d:\\andx');
console.log('Fixed ALL files encoding!');
