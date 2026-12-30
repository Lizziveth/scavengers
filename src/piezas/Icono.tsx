/**todo esto esta copiado tal cual de figma*/
const DIBUJOS = {
lupa: [
16,
16,
'0 0 16 16',
'M11.5 6.5A5 5 0 1 1 1.5 6.5A5 5 0 1 1 11.5 6.5M10.5 10.5L15 15',
],
abajo: [12, 8, '0 0 12 8', 'M1 1L6 6L11 1'],
derecha: [8, 12, '0 0 8 12', 'M1 1L6 6L1 11'],
volver: [16, 10, '0 0 16 10', 'M16 5H2M6 1L2 5L6 9'],
cerrar: [14, 14, '0 0 14 14', 'M1 1L13 13M13 1L1 13'],
latido: [56, 18, '0 0 60 19', 'M0 10H18L22 7L26 10H31L35 2L40 17L44 6L47 10H60'],
} as const
type Props = { nombre: keyof typeof DIBUJOS; color?: string }
export function Icono({ nombre, color = 'var(--laton)' }: Props) {
const [ancho, alto, recuadro, trazo] = DIBUJOS[nombre]
return (
<svg
width={ancho}
height={alto}
viewBox={recuadro}
fill="none"
style={{ display: 'block', flex: 'none' }}
aria-hidden="true"
>
<path d={trazo} stroke={color} strokeWidth="1.5" strokeLinejoin="round" />
</svg>
)
}
