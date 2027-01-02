import type { Entorno } from './Bot.ts'

export { Bot } from './Bot.ts'

const despierta = (entorno: Entorno) =>
  entorno.BOT.getByName('unico').fetch('https://bot/')

export default {
  /** /bot dice cómo está el bot. Lo demás es la web de siempre */
  async fetch(pedido: Request, entorno: Entorno) {
    if (new URL(pedido.url).pathname !== '/bot') return entorno.ASSETS.fetch(pedido)
    const { body } = await despierta(entorno)
    return new Response(body, {
      headers: {
        'content-type': 'text/plain; charset=utf-8',
        'cache-control': 'no-store',
        'x-robots-tag': 'noindex',
      },
    })
  },
  /** Cada minuto comprueba que siga conectado */
  async scheduled(_: unknown, entorno: Entorno) {
    await despierta(entorno)
  },
}
