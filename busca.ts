import { readdirSync, readFileSync } from 'node:fs'
import { prepara } from './pruebas/base.ts'

const { db } = await prepara()
for (const f of readdirSync('sql/datos').sort()) {
  try {
    await db.exec(readFileSync('sql/datos/' + f, 'utf8'))
    console.log('bien', f)
  } catch (e: any) {
    console.log('MAL ', f, '\n', e.message, '\n', e.detail)
    break
  }
}
process.exit()
