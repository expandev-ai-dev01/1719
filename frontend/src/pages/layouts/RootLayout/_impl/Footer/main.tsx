/**
 * @component Footer
 * @summary Main application footer
 * @domain core
 * @type layout-component
 * @category layout
 */
export const Footer = () => {
  return (
    <footer className="border-t border-gray-200 bg-gray-50">
      <div className="container mx-auto px-4 py-8">
        <div className="text-center text-gray-600">
          <p>&copy; {new Date().getFullYear()} LoveCakes. Todos os direitos reservados.</p>
        </div>
      </div>
    </footer>
  );
};
