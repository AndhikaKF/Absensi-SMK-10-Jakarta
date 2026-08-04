"const http = require('http');
const fs = require('fs');
const path = require('path');

// Dummy file
fs.writeFileSync('dummy.jpg', 'fake image content');

// Login to get token
const loginBody = JSON.stringify({
  name: "Andhika",
  class: "XI-RPL",
  attendance_number: 5,
  nis: "20300005"
});

const reqLogin = http.request({
  hostname: 'localhost',
  port: 3000,
  path: '/api/auth/login',
  method: 'POST',
  headers: {
    'Content-Type': 'application/json',
    'Content-Length': Buffer.byteLength(loginBody)
  }
}, res => {
  let d = '';
  res.on('data', c => d += c);
  res.on('end', () => {
    const response = JSON.parse(d);
    const token = response.data.token;
    console.log('Got token:', token.substring(0, 20) + '...');
    
    // Now POST multipart to /api/attendance/face
    const boundary = '----WebKitFormBoundary7MA4YWxkTrZu0gW';
    const body = `--${boundary}\\r\
Content-Disposition: form-data; name="latitude"\\r\
\\r\
-6.255807\\r\
--${boundary}\\r\
Content-Disposition: form-data; name="longitude"\\r\
\\r\
106.869847\\r\
--${boundary}\\r\
Content-Disposition: form-data; name="face_image"; filename="dummy.jpg"\\r\
Content-Type: image/jpeg\\r\
\\r\
fake image content\\r\
--${boundary}--\\r\
`;
    
    const reqUpload = http.request({
      hostname: 'localhost',
      port: 3000,
      path: '/api/attendance/face',
      method: 'POST',
      headers: {
        'Authorization': `Bearer ${token}`,
        'Content-Type': `multipart/form-data; boundary=${boundary}`,
        'Content-Length': Buffer.byteLength(body)
      }
    }, resUp => {
      let dUp = '';
      resUp.on('data', c => dUp += c);
      resUp.on('end', () => {
        console.log('Upload Status:', resUp.statusCode);
        console.log('Upload Response:', dUp);
        process.exit(0);
      });
    });
    
    reqUpload.on('error', e => {
      console.log('Upload error:', e.message);
      process.exit(1);
    });
    
    reqUpload.write(
<truncated 158 bytes>
