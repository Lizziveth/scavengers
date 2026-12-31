import { createBrowserRouter } from 'react-router'
import MarcoDeHoja from './hoja/MarcoDeHoja.tsx'
import { Marco } from './marco/Marco.tsx'
import AlgoFallo from './paginas/AlgoFallo.tsx'
import Basico from './paginas/Basico.tsx'
import Calculadora from './paginas/Calculadora.tsx'
import Habilidades from './paginas/Habilidades.tsx'
import Inventario from './paginas/Inventario.tsx'
import Inicio from './paginas/Inicio.tsx'
import Showcase from './paginas/Showcase.tsx'
import NoExiste from './paginas/NoExiste.tsx'
import PanelFormulas from './paginas/PanelFormulas.tsx'
import Personajes from './paginas/Personajes.tsx'
export const rutas = createBrowserRouter([
  {
    element: <Marco />,
    errorElement: <AlgoFallo />,
    children: [
      { index: true, element: <Inicio /> },
      { path: 'personajes', element: <Personajes /> },
      {
        path: 'personajes/:slug',
        element: <MarcoDeHoja />,
        children: [
          { index: true, element: <Basico /> },
          { path: 'inventario', element: <Inventario /> },
          { path: 'habilidades', element: <Habilidades /> },
          { path: 'calculadora', element: <Calculadora /> },
        ],
      },
      { path: 'panel/formulas', element: <PanelFormulas /> },

      { path: 'showcase', element: <Showcase /> },
      { path: '*', element: <NoExiste /> },
    ],
  },
])
