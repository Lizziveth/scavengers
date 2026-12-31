# Scavengers

La web del grupo: hojas de personaje, reglas, historia y Crónica.

## Empezar

```bash
npm install
npm run dev
```

Hace falta un archivo `.env.local`. En `.env.example` está lo que lleva.

## Órdenes

- `npm run dev`: enciende la web en tu ordenador
- `npm test`: prueba los cálculos, las fórmulas y los permisos
- `npm run navegador`: abre la web y pulsa los botones
- `npm run publica`: todo lo que comprueba Cloudflare antes de publicar

## Dónde está cada cosa

- `sql`: las tablas y los permisos, en orden. Un cambio es un archivo nuevo
- `sql/datos`: lo que se cargó de los Excel. Después se cambia desde la web
- `src/lib`: los cálculos y lo que se pide a la base de datos, con sus pruebas
- `src/piezas`: botones, campos, ventanas: lo que se usa en todas partes
- `src/hoja`, `src/historia`, `src/mecanicas`, `src/panel`: cada zona de la web
- `src/paginas`: una por dirección
- `pruebas`: permisos y datos, contra una base de datos de verdad
- `navegador`: recorridos por la web publicada en tu ordenador

## Copias

Cada noche, en el repositorio `scavengers-copias`. Se ensaya cada seis meses.
