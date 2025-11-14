import { Link } from 'react-router-dom';

/**
 * @page NotFoundPage
 * @summary 404 error page for non-existent routes
 * @domain core
 * @type error-page
 * @category public
 */
export const NotFoundPage = () => {
  return (
    <div className="container mx-auto px-4 py-16">
      <div className="text-center">
        <h1 className="mb-4 text-6xl font-bold text-gray-900">404</h1>
        <p className="mb-8 text-xl text-gray-600">Página não encontrada</p>
        <Link
          to="/"
          className="inline-block rounded-md bg-pink-600 px-8 py-3 text-lg font-semibold text-white hover:bg-pink-700"
        >
          Voltar para Início
        </Link>
      </div>
    </div>
  );
};

export default NotFoundPage;
