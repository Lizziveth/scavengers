import { createBrowserRouter } from 'react-router'
import { Marco } from './marco/Marco.tsx'
import AlgoFallo from './paginas/AlgoFallo.tsx'
import Inicio from './paginas/Inicio.tsx'
import Showcase from './paginas/Showcase.tsx'
import NoExiste from './paginas/NoExiste.tsx'
export const rutas = createBrowserRouter([
  {
    element: <Marco />,
    errorElement: <AlgoFallo />,
    children: [
      { index: true, element: <Inicio /> },
      { path: 'showcase', element: <Showcase /> },
      { path: '*', element: <NoExiste /> },
    ],
  },
])
