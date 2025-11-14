import { Link } from 'react-router-dom';

/**
 * @component Header
 * @summary Main application header with navigation
 * @domain core
 * @type layout-component
 * @category navigation
 */
export const Header = () => {
  return (
    <header className="border-b border-gray-200 bg-white">
      <div className="container mx-auto px-4">
        <div className="flex h-16 items-center justify-between">
          <Link to="/" className="text-2xl font-bold text-pink-600">
            LoveCakes
          </Link>
          <nav className="flex gap-6">
            <Link to="/" className="text-gray-700 hover:text-pink-600">
              Início
            </Link>
            <Link to="/produtos" className="text-gray-700 hover:text-pink-600">
              Produtos
            </Link>
          </nav>
        </div>
      </div>
    </header>
  );
};
