// Renders Shinkai's neon, eclipse and deep-sea wallpapers from shinkai-scenes.html: for
// each scene the wallpaper, its switched-off copy for the focus sign, and its
// power-on intro (2560x1440, 30 fps).
//
// usage: node shinkai-scenes.mjs <out-dir> [scene ...]
//   writes <out-dir>/<NN-scene>.png, <out-dir>/intros/<NN-scene>.mp4 and
//   <out-dir>/off/shinkai-<scene>-off.png
//
// Needs chromium, ffmpeg and Noto Sans CJK (for the 深海 sign). The headless
// browser posts each frame back to a server on localhost.
import http from 'node:http'
import fs from 'node:fs'
import os from 'node:os'
import path from 'node:path'
import { spawn, execFileSync } from 'node:child_process'

// The number is the order in the theme's rotation: neon-code comes first, so a
// switch to Shinkai lands on it. "0x" sorts before the pixel scenes' "1-".
const order = { 'neon-code': '01', 'shinkai-sign': '02', 'eclipse': '03', 'first-light': '04', 'seabed-base': '05' }
const [out, ...picked] = process.argv.slice(2)
const scenes = picked.length ? picked : Object.keys(order)
if (!out || scenes.some(s => !order[s])) {
  console.error('usage: node shinkai-scenes.mjs <out-dir> [' + Object.keys(order).join('|') + ' ...]')
  process.exit(1)
}
const page = path.join(import.meta.dirname, 'shinkai-scenes.html')
fs.mkdirSync(path.join(out, 'intros'), { recursive: true })
fs.mkdirSync(path.join(out, 'off'), { recursive: true })

for (const scene of scenes) {
  const tmp = fs.mkdtempSync(path.join(os.tmpdir(), 'shinkai-'))
  let finish, fail
  const done = new Promise((res, rej) => { finish = res; fail = rej })
  const server = http.createServer((req, res) => {
    if (req.method === 'GET') { res.setHeader('content-type', 'text/html'); return fs.createReadStream(page).pipe(res) }
    const parts = []
    req.on('data', d => parts.push(d)).on('end', () => {
      const body = Buffer.concat(parts), m = req.url.match(/^\/save\/([\w.]+)$/)
      if (m) fs.writeFileSync(path.join(tmp, m[1]), body)
      res.end()
      if (req.url === '/done') finish()
      if (req.url === '/fail') fail(new Error(body.toString()))
    })
  })
  await new Promise(r => server.listen(0, '127.0.0.1', r))
  const browser = spawn('chromium', ['--headless', '--disable-extensions', `--user-data-dir=${tmp}/profile`,
    '--remote-debugging-port=0', `http://127.0.0.1:${server.address().port}/?render&scene=${scene}`], { stdio: 'ignore' })
  browser.on('exit', () => fail(new Error('chromium exited early')))
  try {
    await done
    const name = `${order[scene]}-${scene}`
    fs.copyFileSync(`${tmp}/still.png`, path.join(out, `${name}.png`))
    fs.copyFileSync(`${tmp}/off.png`, path.join(out, 'off', `shinkai-${scene}-off.png`))
    execFileSync('ffmpeg', ['-v', 'error', '-y', '-framerate', '30', '-i', `${tmp}/f%04d.png`, '-c:v', 'libx264',
      '-preset', 'slow', '-crf', '16', '-pix_fmt', 'yuv420p', '-movflags', '+faststart', path.join(out, 'intros', `${name}.mp4`)])
    console.log(name)
  } finally {
    const gone = new Promise(r => browser.once('exit', r))
    browser.kill(); await gone; server.close()
    fs.rmSync(tmp, { recursive: true, force: true, maxRetries: 5 })
  }
}
