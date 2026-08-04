const fs = require('fs');
const PNG = require('pngjs').PNG;

const inputPath = './andx/assets/images/logo.png';
const outputPath = './andx/assets/images/logo.png';

console.log('Reading logo image from:', inputPath);

fs.createReadStream(inputPath)
  .pipe(new PNG())
  .on('parsed', function() {
    console.log(`Image parsed successfully. Width: ${this.width}, Height: ${this.height}`);
    let transparentCount = 0;

    for (let y = 0; y < this.height; y++) {
      for (let x = 0; x < this.width; x++) {
        let idx = (this.width * y + x) << 2;

        let r = this.data[idx];
        let g = this.data[idx+1];
        let b = this.data[idx+2];

        // Match pixels that are extremely close to white
        // Threshold: R, G, B all greater than 245
        if (r > 245 && g > 245 && b > 245) {
          this.data[idx] = 0;
          this.data[idx+1] = 0;
          this.data[idx+2] = 0;
          this.data[idx+3] = 0; // Alpha channel = 0
          transparentCount++;
        }
      }
    }

    console.log(`Made ${transparentCount} white pixels transparent.`);

    this.pack()
      .pipe(fs.createWriteStream(outputPath))
      .on('finish', () => {
        console.log('Image written successfully to:', outputPath);
        process.exit(0);
      })
      .on('error', (err) => {
        console.error('Error writing image:', err);
        process.exit(1);
      });
  })
  .on('error', (err) => {
    console.error('Error parsing image:', err);
    process.exit(1);
  });
