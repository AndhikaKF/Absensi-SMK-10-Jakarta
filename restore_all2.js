const fs = require('fs');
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

async function restoreFromLog(logPath, fileStates) {
    if (!fs.existsSync(logPath)) return;
    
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
                            let f = targetFile.replace(/\\/g, '/').toLowerCase();
                            fileStates[f] = parseDoubleEncoded(args.CodeContent);
                        }
                    }
                    else if (call.name === 'replace_file_content') {
                        const args = call.args;
                        const targetFile = parseDoubleEncoded(args.TargetFile);
                        if (targetFile) {
                            let f = targetFile.replace(/\\/g, '/').toLowerCase();
                            if (fileStates[f]) {
                                fileStates[f] = fileStates[f].replace(parseDoubleEncoded(args.TargetContent), parseDoubleEncoded(args.ReplacementContent));
                            }
                        }
                    }
                    else if (call.name === 'multi_replace_file_content') {
                        const args = call.args;
                        const targetFile = parseDoubleEncoded(args.TargetFile);
                        if (targetFile) {
                            let f = targetFile.replace(/\\/g, '/').toLowerCase();
                            if (fileStates[f] && args.ReplacementChunks) {
                                let chunks = typeof args.ReplacementChunks === 'string' ? JSON.parse(args.ReplacementChunks) : args.ReplacementChunks;
                                for (const chunk of chunks) {
                                    fileStates[f] = fileStates[f].replace(parseDoubleEncoded(chunk.TargetContent), parseDoubleEncoded(chunk.ReplacementContent));
                                }
                            }
                        }
                    }
                }
            }

            if (step.type === 'TOOL_RESPONSE' && step.content) {
                const viewFileMatch = step.content.match(/File Path: `file:\/\/\/(.*?)`
Total Lines:.*
Total Bytes:.*
Showing lines.*
.*<line_number>: <original_line>.*
([\s\S]*?)(?=

(?:The above content|$))/);
                if (viewFileMatch) {
                    let f = viewFileMatch[1].replace(/\\/g, '/').toLowerCase();
                    const linesText = viewFileMatch[2];
                    const reconstructedLines = linesText.split('
').map(l => {
                        const idx = l.indexOf(': ');
                        return idx !== -1 ? l.substring(idx + 2) : l;
                    }).join('
');
                    fileStates[f] = reconstructedLines;
                }
            }
        } catch (e) {
        }
    }
}

async function restore() {
    const fileStates = {};
    
    const brainDir = 'C:\\Users\\LENOVO\\.gemini\\antigravity-ide\\brain';
    const dirs = fs.readdirSync(brainDir);
    
    for (const d of dirs) {
        const logPath = path.join(brainDir, d, '.system_generated', 'logs', 'transcript.jsonl');
        if (fs.existsSync(logPath)) {
            console.log("Processing", logPath);
            await restoreFromLog(logPath, fileStates);
        }
    }

    let restoredCount = 0;
    for (const [f, content] of Object.entries(fileStates)) {
        if (!f.startsWith('d:/andx/')) continue;
        if (f.includes('restore') || f.includes('restored_files')) continue; // skip script itself
        
        const targetPath = f;
        try {
            const dir = path.dirname(targetPath);
            if (!fs.existsSync(dir)){
                fs.mkdirSync(dir, { recursive: true });
            }
            if (content) {
                fs.writeFileSync(targetPath, content);
                restoredCount++;
            }
        } catch(e) {
            console.error("Failed to write " + f, e);
        }
    }

    console.log("Restoration fixed! Recovered " + restoredCount + " files.");
}

restore();
