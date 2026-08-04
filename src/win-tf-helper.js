'use strict';
const path = require('path');
const fs = require('fs');

if (process.platform === 'win32') {
    const dllPath = path.resolve(__dirname, '../node_modules/@tensorflow/tfjs-node/deps/lib');
    if (fs.existsSync(dllPath)) {
        if (process.addDllDirectory) {
            try {
                process.addDllDirectory(dllPath);
            } catch (e) {
                // Ignore if not supported or fails
            }
        }
        process.env.PATH = dllPath + ';' + process.env.PATH;
        console.log('Processed Windows TensorFlow DLL paths.');
    }
}
