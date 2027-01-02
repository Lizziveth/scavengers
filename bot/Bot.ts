import { responde } from './dados.ts'

/** Lo que Cloudflare le da al bot */
export type Entorno = {
  /** La llave del bot. Se pone en Cloudflare, nunca en el código */
  DISCORD_TOKEN?: string
  BOT: { getByName(nombre: string): { fetch(url: string): Promise<Response> } }
  ASSETS: { fetch(pedido: Request): Promise<Response> }
  /** Solo para probarlo sin Discord */
  DISCORD_GATEWAY?: string
  DISCORD_API?: string
}
type Estado = {
  storage: {
    get<T>(clave: string): Promise<T | undefined>
    put(clave: string, valor: unknown): Promise<void>
    delete(clave: string): Promise<unknown>
  }
}
type Aviso = { op: number; d: any; s: number | null; t: string | null }

/** Los mensajes de los canales, los privados y lo que dicen */
const PERMISOS = (1 << 9) | (1 << 12) | (1 << 15)
/** Ver canales, escribir, leer el historial y escribir en hilos */
const INVITACION = 274877975552
const MINUTO = 60_000
/** Se puede añadir a un servidor (0) o a una cuenta (1), y usarse en servidores,
 * en privado con el bot y en los demás privados y grupos */
const COMANDO = {
  name: 'scav',
  type: 1,
  description: 'Roll dice: 1d20+5',
  options: [
    { type: 3, name: 'dice', description: '1d20+5, 4d6k3, 8#3d20', required: true },
  ],
  integration_types: [0, 1],
  contexts: [0, 1, 2],
}

/** Lo que hay que arreglar a mano. Reintentarlo seguido no sirve */
const POR_ARREGLAR: Record<number, string> = {
  4004: 'Discord no reconoce la llave. Crea otra con "Reset Token" y cámbiala en Cloudflare, en DISCORD_TOKEN.',
  4014: 'Falta encender "Message Content Intent" en la página de tu bot en Discord, apartado Bot.',
}

/** El bot, conectado a Discord todo el día. Solo hay uno */
export class Bot {
  private readonly estado: Estado
  private readonly entorno: Entorno
  private ws: WebSocket | null = null
  private latido: ReturnType<typeof setInterval> | undefined
  private contesto = true
  /** Ya dentro, y desde cuándo lo intenta */
  private listo = false
  private desde = 0
  private hayComando = false
  private sesion: { id: string; url: string } | null = null
  private ultimo: number | null = null
  private yo: { id: string; nombre: string; app: string } | null = null
  private problema = ''
  private fallos = 0

  constructor(estado: Estado, entorno: Entorno) {
    this.estado = estado
    this.entorno = entorno
  }

  /** Lo llaman cada minuto, y al abrir /bot. Si no está conectado, se conecta */
  async fetch() {
    if (!this.entorno.DISCORD_TOKEN) {
      return new Response('Falta poner DISCORD_TOKEN en Cloudflare.')
    }
    // Discord no llegó a contestar: esa conexión no sirve
    if (!this.listo && Date.now() - this.desde > MINUTO / 2) this.corta()
    if (!this.ws) {
      const noAntesDe = (await this.estado.storage.get<number>('noAntesDe')) ?? 0
      if (Date.now() >= noAntesDe && !this.ws) this.conecta()
    }
    for (let i = 0; i < 20 && this.ws && !this.listo; i++) {
      await new Promise((sigue) => setTimeout(sigue, 250))
    }
    if (this.listo && !this.hayComando) await this.apuntaComando()
    return new Response(this.resumen())
  }

  private resumen() {
    if (this.listo && this.yo) {
      const enlace = `https://discord.com/oauth2/authorize?client_id=${this.yo.app}`
      return [
        `Conectado a Discord como ${this.yo.nombre}.`,
        `Para meterlo en tu servidor, abre:\n${enlace}&scope=bot&permissions=${INVITACION}`,
        this.hayComando
          ? `Para añadirlo a tu cuenta y usar /roll en cualquier lado, abre:\n${enlace}&scope=applications.commands&integration_type=1`
          : '/roll todavía no está. Enciende "User Install" en la página de tu bot en Discord, apartado Installation, y recarga en un minuto.',
      ].join('\n\n')
    }
    return this.problema
      ? `No está conectado. ${this.problema}\n\nCuando lo arregles, tarda hasta cinco minutos en volver a intentarlo.`
      : 'Conectando con Discord. Recarga en un minuto.'
  }

  private conecta() {
    const { DISCORD_GATEWAY = 'wss://gateway.discord.gg' } = this.entorno
    const ws = new WebSocket(
      `${this.sesion?.url ?? DISCORD_GATEWAY}/?v=10&encoding=json`,
    )
    this.ws = ws
    this.desde = Date.now()
    ws.addEventListener('message', ({ data }) => {
      if (ws === this.ws) this.recibe(JSON.parse(String(data)))
    })
    ws.addEventListener('close', ({ code }) => this.seCierra(ws, code))
    ws.addEventListener('error', () => this.seCierra(ws, 0))
  }

  private manda(op: number, d: unknown) {
    if (this.ws?.readyState === WebSocket.OPEN) this.ws.send(JSON.stringify({ op, d }))
  }

  private recibe({ op, d, s, t }: Aviso) {
    this.ultimo = s ?? this.ultimo
    if (op === 10) this.saluda(d.heartbeat_interval)
    if (op === 11) this.contesto = true
    if (op === 1) this.manda(1, this.ultimo)
    // Discord pide volver a entrar. Con d en false, desde cero
    if (op === 7) this.corta()
    if (op === 9) {
      if (!d) this.sesion = null
      this.corta()
    }
    if (op !== 0) return
    if (t === 'READY') {
      this.sesion = { id: d.session_id, url: d.resume_gateway_url }
      this.yo = { id: d.user.id, nombre: d.user.username, app: d.application.id }
    }
    if (t === 'READY' || t === 'RESUMED') {
      this.listo = true
      this.problema = ''
      this.fallos = 0
      this.estado.storage.delete('noAntesDe')
    }
    if (t === 'MESSAGE_CREATE') this.contesta(d)
    if (t === 'INTERACTION_CREATE') this.contestaComando(d)
  }

  /** Al entrar: el latido, que le dice a Discord que sigue vivo, y quién es */
  private saluda(cada: number) {
    clearInterval(this.latido)
    this.contesto = true
    this.latido = setInterval(() => {
      // Sin respuesta al anterior, la conexión está muerta
      if (!this.contesto) return this.corta()
      this.contesto = false
      this.manda(1, this.ultimo)
    }, cada)
    const token = this.entorno.DISCORD_TOKEN
    if (this.sesion) {
      return this.manda(6, { token, session_id: this.sesion.id, seq: this.ultimo })
    }
    this.manda(2, {
      token,
      intents: PERMISOS,
      properties: { os: 'linux', browser: 'scavengers', device: 'scavengers' },
      presence: {
        activities: [{ name: 'dados', type: 4, state: 'Escribe 1d20+5' }],
        status: 'online',
        afk: false,
        since: null,
      },
    })
  }

  private corta() {
    const ws = this.ws
    // Con 1000 Discord daría la sesión por terminada
    ws?.close(4900)
    if (ws) this.seCierra(ws, 4900)
  }

  private async seCierra(ws: WebSocket, codigo: number) {
    if (ws !== this.ws) return
    this.ws = null
    this.listo = false
    clearInterval(this.latido)
    this.problema = POR_ARREGLAR[codigo] ?? ''
    // Estas sesiones ya no se pueden retomar
    if (this.problema || [1000, 1001, 4007, 4009].includes(codigo)) this.sesion = null
    if (this.problema) this.yo = null
    // Discord cambia la llave si se entra más de mil veces al día: cada fallo espera más
    const espera = this.problema
      ? 5 * MINUTO
      : Math.min(1000 * 4 ** this.fallos, 5 * MINUTO)
    this.fallos++
    if (this.fallos > 3) this.sesion = null
    await this.estado.storage.put('noAntesDe', Date.now() + espera)
    if (espera < MINUTO) {
      setTimeout(() => !this.ws && this.conecta(), espera)
    }
  }

  private async contesta(m: any) {
    if (m.author.bot || !this.yo) return
    const texto = String(m.content)
    const mencion = new RegExp(`^<@!?${this.yo.id}>\\s*`)
    const leHablan = !m.guild_id || mencion.test(texto)
    const content = responde(texto.replace(mencion, ''), leHablan)
    if (!content) return
    const cuerpo = JSON.stringify({
      content,
      message_reference: { message_id: m.id, fail_if_not_exists: false },
      // La nota la escribe quien tira: que no pueda avisar a todo el servidor
      allowed_mentions: { parse: [], replied_user: true },
    })
    await this.envia(`/channels/${m.channel_id}/messages`, cuerpo)
  }

  /** /roll, que también sirve donde el bot no está */
  private async contestaComando(i: any) {
    if (i.type !== 2 || i.data.name !== COMANDO.name) return
    const content = responde(String(i.data.options?.[0]?.value ?? ''), true)
    const data = content
      ? { content, allowed_mentions: { parse: [] } }
      : // 64: solo lo ve quien tira
        { content: 'No entiendo esa tirada. Prueba con 1d20+5.', flags: 64 }
    await this.envia(
      `/interactions/${i.id}/${i.token}/callback`,
      JSON.stringify({ type: 4, data }),
    )
  }

  /** Le dice a Discord que existe /roll. Con una vez basta, mientras no cambie */
  private async apuntaComando() {
    const comando = JSON.stringify(COMANDO)
    if ((await this.estado.storage.get<string>('comando')) === comando) {
      this.hayComando = true
      return
    }
    this.hayComando = await this.envia(
      `/applications/${this.yo!.app}/commands`,
      comando,
    )
    if (this.hayComando) await this.estado.storage.put('comando', comando)
  }

  /** Devuelve si Discord lo ha aceptado */
  private async envia(ruta: string, body: string) {
    const { DISCORD_API = 'https://discord.com/api/v10' } = this.entorno
    for (let intento = 0; intento < 3; intento++) {
      const r = await fetch(DISCORD_API + ruta, {
        method: 'POST',
        headers: {
          authorization: `Bot ${this.entorno.DISCORD_TOKEN}`,
          'content-type': 'application/json',
          'user-agent': 'DiscordBot (https://scavengers.rolsito.workers.dev, 1)',
        },
        body,
      })
      if (r.ok) return true
      console.warn('Discord no lo aceptó', r.status)
      if (r.status !== 429 && r.status < 500) return false
      const espera = Number(r.headers.get('retry-after')) || 1
      await new Promise((sigue) => setTimeout(sigue, Math.min(espera, 10) * 1000))
    }
    return false
  }
}
