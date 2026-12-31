import { createBrowserRouter } from 'react-router'
import MarcoDeHoja from './hoja/MarcoDeHoja.tsx'
import { Marco } from './marco/Marco.tsx'
import AlgoFallo from './paginas/AlgoFallo.tsx'
import Basico from './paginas/Basico.tsx'
import Inicio from './paginas/Inicio.tsx'
import Showcase from './paginas/Showcase.tsx'
import NoExiste from './paginas/NoExiste.tsx'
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
        children: [{ index: true, element: <Basico /> }],
      },
      { path: 'showcase', element: <Showcase /> },
      { path: '*', element: <NoExiste /> },
    ],
  },
])
