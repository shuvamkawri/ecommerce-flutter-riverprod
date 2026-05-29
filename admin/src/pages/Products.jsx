import { useState, useEffect, useCallback } from 'react';
import { Link } from 'react-router-dom';
import { getProducts, deleteProduct } from '../api/apiClient';

export default function Products() {
  const [data, setData]       = useState({ products: [], total: 0 });
  const [loading, setLoading] = useState(true);
  const [search, setSearch]   = useState('');
  const [page, setPage]       = useState(0);
  const limit = 10;

  const load = useCallback(() => {
    setLoading(true);
    getProducts({ limit, skip: page * limit })
      .then(({ data }) => setData(data))
      .finally(() => setLoading(false));
  }, [page]);

  useEffect(() => { load(); }, [load]);

  const handleDelete = async (id) => {
    if (!confirm('Delete this product?')) return;
    await deleteProduct(id);
    load();
  };

  const filtered = search
    ? data.products.filter(p => p.title.toLowerCase().includes(search.toLowerCase()))
    : data.products;

  return (
    <div className="space-y-6">
      <div className="flex items-center justify-between">
        <div>
          <h2 className="text-2xl font-bold text-gray-900">Products</h2>
          <p className="text-gray-500 text-sm mt-1">{data.total} products total</p>
        </div>
        <Link to="/products/new" className="btn-primary">+ Add Product</Link>
      </div>

      <div className="card">
        <div className="mb-4">
          <input
            type="text"
            className="input max-w-xs"
            placeholder="Search products…"
            value={search}
            onChange={(e) => setSearch(e.target.value)}
          />
        </div>

        {loading ? (
          <div className="py-20 text-center text-gray-400">Loading…</div>
        ) : filtered.length === 0 ? (
          <div className="py-20 text-center text-gray-400">No products found.</div>
        ) : (
          <>
            <div className="overflow-x-auto">
              <table className="min-w-full text-sm">
                <thead>
                  <tr className="border-b border-gray-100">
                    <th className="text-left py-3 pr-4 font-medium text-gray-500">Product</th>
                    <th className="text-left py-3 pr-4 font-medium text-gray-500">Category</th>
                    <th className="text-left py-3 pr-4 font-medium text-gray-500">Price</th>
                    <th className="text-left py-3 pr-4 font-medium text-gray-500">Stock</th>
                    <th className="text-left py-3 pr-4 font-medium text-gray-500">Rating</th>
                    <th className="text-right py-3     font-medium text-gray-500">Actions</th>
                  </tr>
                </thead>
                <tbody className="divide-y divide-gray-50">
                  {filtered.map((p) => (
                    <tr key={p.id} className="hover:bg-gray-50">
                      <td className="py-3 pr-4">
                        <div className="flex items-center gap-3">
                          <img src={p.thumbnail} alt={p.title} className="w-10 h-10 rounded-lg object-cover bg-gray-100" onError={e => { e.target.src = 'https://via.placeholder.com/40'; }} />
                          <div>
                            <p className="font-medium text-gray-900 line-clamp-1">{p.title}</p>
                            <p className="text-xs text-gray-500">{p.brand}</p>
                          </div>
                        </div>
                      </td>
                      <td className="py-3 pr-4">
                        <span className="badge bg-indigo-50 text-indigo-700 capitalize">{p.category}</span>
                      </td>
                      <td className="py-3 pr-4 font-medium">
                        ${p.price.toFixed(2)}
                        {p.discountPercentage > 0 && (
                          <span className="ml-1 text-xs text-green-600">-{p.discountPercentage}%</span>
                        )}
                      </td>
                      <td className="py-3 pr-4">
                        <span className={p.stock <= 5 ? 'text-red-600 font-medium' : 'text-gray-700'}>{p.stock}</span>
                      </td>
                      <td className="py-3 pr-4">⭐ {p.rating.toFixed(1)}</td>
                      <td className="py-3 text-right">
                        <Link to={`/products/${p.id}`} className="text-indigo-600 hover:underline mr-4 text-sm">Edit</Link>
                        <button onClick={() => handleDelete(p.id)} className="text-red-600 hover:underline text-sm">Delete</button>
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>

            <div className="flex items-center justify-between mt-4 pt-4 border-t border-gray-100">
              <p className="text-sm text-gray-500">
                Showing {page * limit + 1}–{Math.min((page + 1) * limit, data.total)} of {data.total}
              </p>
              <div className="flex gap-2">
                <button onClick={() => setPage(p => p - 1)} disabled={page === 0} className="btn-secondary px-3 py-1.5 text-sm disabled:opacity-40">← Prev</button>
                <button onClick={() => setPage(p => p + 1)} disabled={(page + 1) * limit >= data.total} className="btn-secondary px-3 py-1.5 text-sm disabled:opacity-40">Next →</button>
              </div>
            </div>
          </>
        )}
      </div>
    </div>
  );
}
