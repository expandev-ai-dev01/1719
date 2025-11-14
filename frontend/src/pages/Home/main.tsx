import { Link } from 'react-router-dom';

/**
 * @page HomePage
 * @summary Landing page with welcome message and call to action
 * @domain core
 * @type landing-page
 * @category public
 */
export const HomePage = () => {
  return (
    <div className="container mx-auto px-4 py-16">
      <div className="text-center">
        <h1 className="mb-4 text-5xl font-bold text-gray-900">Bem-vindo à LoveCakes</h1>
        <p className="mb-8 text-xl text-gray-600">
          Bolos artesanais feitos com amor e ingredientes selecionados
        </p>
        <Link
          to="/produtos"
          className="inline-block rounded-md bg-pink-600 px-8 py-3 text-lg font-semibold text-white hover:bg-pink-700"
        >
          Ver Produtos
        </Link>
      </div>
    </div>
  );
};

export default HomePage;
