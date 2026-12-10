import { errors } from './http.js';

export function validateImage(bytes, mime) {
  const starts = values => values.every((value, index) => bytes[index] === value);
  const text = (start, end) => new TextDecoder().decode(bytes.slice(start, end));
  let valid = false;
  if (mime === 'image/png' && bytes.length >= 33) {
    valid = starts([137, 80, 78, 71, 13, 10, 26, 10]) && text(12, 16) === 'IHDR';
    const view = new DataView(bytes.buffer, bytes.byteOffset, bytes.byteLength);
    const width = view.getUint32(16), height = view.getUint32(20);
    valid = valid && width > 0 && height > 0 && width <= 8192 && height <= 8192;
  } else if (mime === 'image/jpeg' && bytes.length >= 12) {
    valid = starts([255, 216, 255]) && bytes[bytes.length - 2] === 255 && bytes[bytes.length - 1] === 217;
  } else if (mime === 'image/webp' && bytes.length >= 30) {
    valid = text(0, 4) === 'RIFF' && text(8, 12) === 'WEBP';
  }
  if (!valid) throw errors.badRequest('File content does not match a supported image');
}
