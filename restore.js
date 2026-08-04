"const fs = require('fs');
const readline = require('readline');
const path = require('path');

function parseDoubleEncoded(val) {
    if (typeof val === 'string' && val.startsWith('"')) {
        try {
            let first = JSON.parse(val);
            if (typeof first === 'string') {
                return first;
            }
            return first;
        } catch(e) {
            return val;
        }
    }
    return val;
}

async function restore() {
    const logPath = 'C:\\\\Users\\\\LENOVO\\\\.gemini\\\\antigravity-ide\\\\brain\\\\9843c8a9-b847-459a-80b6-b804da5fe5d0\\\\.system_generated\\\\logs\\\\transcript.jsonl';
    const fileStates = {}; // filePath -> content string

    const fileStream = fs.createReadStream(logPath);
    const rl = readline.createInterface({
        input: fileStream,
        crlfDelay: Infinity
    });

    for await (const line of rl) {
        try {
            const step = JSON.parse(line);
            
            if (step.tool_calls) {
                for (const call of step.tool_calls) {
                    if (call.name === 'write_to_file') {
                        const args = call.args;
                        const targetFile = parseDoubleEncoded(args.TargetFile);
                        if (targetFile && parseDoubleEncoded(args.IsArtifact) !== true && parseDoubleEncoded(args.IsArtifact) !== 'true') {
                            let f = targetFile.replace(/\\\\/g, '/').toLowerCase();
                            fileStates[f] = parseDoubleEncoded(args.CodeContent);
                        }
                    }
                    else if (call.name === 'replace_file_content') {
                        const args = call.args;
                        const targetFile = parseDoubleEncoded(args.TargetFile);
                        if (targetFile) {
                            let f = targetFile.replace(/\\\\/g, '/').toLowerCase();
                            if (fileStates[f]) {
                                fileS
<truncated 2676 bytes>
