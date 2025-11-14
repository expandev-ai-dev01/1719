import { useParams } from 'react-router-dom';

/**
 * @page ProductDetailPage
 * @summary Product detail page showing cake information
 * @domain product
 * @type detail-page
 * @category catalog
 */
export const ProductDetailPage = () => {
  const { id } = useParams<{ id: string }>();

  return (
    <div className="container mx-auto px-4 py-8">
      <h1 className="mb-8 text-3xl font-bold text-gray-900">Detalhes do Produto</h1>
      <div className="text-center text-gray-600">
        <p>Produto ID: {id}</p>
        <p>Detalhes do produto em desenvolvimento...</p>
      </div>
    </div>
  );
};

export default ProductDetailPage;
