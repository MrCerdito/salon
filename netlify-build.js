// Genera supabase-config.js a partir de las variables de entorno de Netlify.
// Si las variables no existen, deja el archivo local sin modificar (para desarrollo).
const fs = require('fs');

const url = (process.env.SUPABASE_URL || '').trim();
const key = (process.env.SUPABASE_ANON_KEY || '').trim();

if (url && key) {
    const content = [
        '// Archivo generado automaticamente por netlify-build.js',
        '// No edites este archivo si se despliega con Netlify: usa las variables de entorno.',
        `window.SUPABASE_URL = ${JSON.stringify(url)};`,
        `window.SUPABASE_ANON_KEY = ${JSON.stringify(key)};`,
        ''
    ].join('\n');

    fs.writeFileSync('supabase-config.js', content, 'utf8');
    console.log('OK: supabase-config.js generado desde variables de entorno.');
} else {
    console.warn('AVISO: faltan SUPABASE_URL o SUPABASE_ANON_KEY. No se modifico supabase-config.js.');
    console.warn('Define estas variables en Netlify > Site settings > Environment variables.');
}
