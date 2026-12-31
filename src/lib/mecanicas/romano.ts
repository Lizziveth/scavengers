const VALEN = [
  [10, 'X'],
  [9, 'IX'],
  [5, 'V'],
  [4, 'IV'],
  [1, 'I'],
] as const
/** 4 → IV. Hasta 39, que sobra para niveles */
export function romano(n: number): string {
  const cabe = VALEN.find(([vale]) => vale <= n)
  return cabe ? cabe[1] + romano(n - cabe[0]) : ''
}
