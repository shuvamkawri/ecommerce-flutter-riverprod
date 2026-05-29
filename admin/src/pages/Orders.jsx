import { useState, useEffect, useCallback } from 'react';
import { getOrders, updateOrderStatus } from '../api/apiClient';

const STATUSES = ['', 'pending', 'processing', 'shipped', 'delivered', 'cancelled'];

const STATUS_COLORS = {
  pending:    'bg-yellow-100 text-yellow-800',
  processing: 'bg-blue-100   text-blue-800',
  shipped:    'bg-purple-100 text-purple-800',
  delivered:  'bg-green-100  text-green-800',
  cancelled:  'bg-red-100    text-red-800',
};

export default function Orders() {
  const [data, setData]         = useState({ orders: [], total: 0 });
  const [loading, setLoading]   = useState(true);
  const [statusFilter, setStatusFilter] = useState('');
  const [page, setPage]         = useState(0);
  const [selected, setSelected] = useState(null);
  const [updating, setUpdating] = useState(false);
  const limit = 10;

  const load = useCallback(() => {
    setLoading(true);
    const params = { limit, skip: page * limit };
    if (statusFilter) params.status = statusFilter;
    getOrders(params).then(({ data }) => setData(data)).finally(() => setLoading(false));
  }, [page, statusFilter]);

  useEffect(() => { setPage(0); }, [statusFilter]);
  useEffect(() => { load(); }, [load]);

  const handleStatusUpdate = async (orderId, status) => {
    setUpdating(true);
    try {
      await updateOrderStatus(orderId, status);
      load();
      setSelected(null);
    } finally {
      setUpdating(false);
    }
  };

  return (
    <div className="space-y-6">
      <div className="flex items-center justify-between flex-wrap gap-3">
        <div>
          <h2 className="text-2xl font-bold text-gray-900">Orders</h2>
          <p className="text-gray-500 text-sm mt-1">{data.total} total orders</p>
        </div>
        <select className="input w-auto" value={statusFilter} onChange={e => setStatusFilter(e.target.value)}>
          {STATUSES.map(s => <option key={s} value={s}>{s ? s.charAt(0).toUpperCase() + s.slice(1) : 'All Statuses'}</option>)}
        </select>
      </div>

      <div className="card">
        {loading ? (
          <div className="py-20 text-center text-gray-400">Loading…</div>
        ) : data.orders.length === 0 ? (
          <div className="py-20 text-center text-gray-400">No orders found.</div>
        ) : (
          <>
            <div className="overflow-x-auto">
              <table className="min-w-full text-sm">
                <thead>
                  <tr className="border-b border-gray-100">
                    <th className="text-left py-3 pr-4 font-medium text-gray-500">Order</th>
                    <th className="text-left py-3 pr-4 font-medium text-gray-500">Customer</th>
                    <th className="text-left py-3 pr-4 font-medium text-gray-500">Items</th>
                    <th className="text-left py-3 pr-4 font-medium text-gray-500">Total</th>
                    <th className="text-left py-3 pr-4 font-medium text-gray-500">Status</th>
                    <th className="text-left py-3     font-medium text-gray-500">Date</th>
                  </tr>
                </thead>
                <tbody className="divide-y divide-gray-50">
                  {data.orders.map((o) => (
                    <tr key={o.id} className="hover:bg-gray-50 cursor-pointer" onClick={() => setSelected(o)}>
                      <td className="py-3 pr-4 font-mono text-xs text-gray-500">{String(o.id).slice(-8)}</td>
                      <td className="py-3 pr-4 font-medium">{o.userId?.firstName} {o.userId?.lastName}</td>
                      <td className="py-3 pr-4 text-gray-600">{o.items?.length} item{o.items?.length !== 1 ? 's' : ''}</td>
                      <td className="py-3 pr-4 font-semibold">${o.total.toFixed(2)}</td>
                      <td className="py-3 pr-4">
                        <span className={`badge ${STATUS_COLORS[o.status] || 'bg-gray-100 text-gray-700'}`}>{o.status}</span>
                      </td>
                      <td className="py-3 text-gray-500">{new Date(o.createdAt).toLocaleDateString()}</td>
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

      {/* Order detail modal */}
      {selected && (
        <div className="fixed inset-0 bg-black/40 flex items-center justify-center z-50 p-4">
          <div className="bg-white rounded-2xl shadow-xl w-full max-w-lg p-6 max-h-[90vh] overflow-y-auto">
            <div className="flex items-start justify-between mb-5">
              <div>
                <h3 className="text-lg font-semibold">Order Detail</h3>
                <p className="text-xs text-gray-500 font-mono mt-0.5">{selected.id}</p>
              </div>
              <button onClick={() => setSelected(null)} className="text-gray-400 hover:text-gray-600 text-xl leading-none">×</button>
            </div>

            <div className="space-y-4">
              <div className="grid grid-cols-2 gap-3 text-sm">
                <div><p className="text-gray-500">Customer</p><p className="font-medium">{selected.userId?.firstName} {selected.userId?.lastName}</p></div>
                <div><p className="text-gray-500">Date</p><p className="font-medium">{new Date(selected.createdAt).toLocaleString()}</p></div>
                <div><p className="text-gray-500">Payment</p><p className="font-medium">{selected.paymentMethod}</p></div>
                <div><p className="text-gray-500">Total</p><p className="font-semibold text-indigo-600">${selected.total.toFixed(2)}</p></div>
              </div>

              <div>
                <p className="text-sm font-medium text-gray-700 mb-2">Items</p>
                <div className="space-y-2">
                  {selected.items?.map((item, i) => (
                    <div key={i} className="flex items-center gap-3 p-2 bg-gray-50 rounded-lg">
                      {item.thumbnail && <img src={item.thumbnail} alt={item.title} className="w-10 h-10 rounded object-cover" />}
                      <div className="flex-1 min-w-0">
                        <p className="text-sm font-medium truncate">{item.title}</p>
                        <p className="text-xs text-gray-500">×{item.quantity} @ ${item.price.toFixed(2)}</p>
                      </div>
                      <p className="text-sm font-medium">${(item.price * item.quantity).toFixed(2)}</p>
                    </div>
                  ))}
                </div>
              </div>

              <div>
                <p className="text-sm font-medium text-gray-700 mb-2">Update Status</p>
                <div className="flex flex-wrap gap-2">
                  {STATUSES.slice(1).map(s => (
                    <button
                      key={s}
                      onClick={() => handleStatusUpdate(selected.id, s)}
                      disabled={updating || selected.status === s}
                      className={`px-3 py-1.5 rounded-lg text-sm font-medium transition-colors ${selected.status === s ? `${STATUS_COLORS[s]} ring-2 ring-offset-1 ring-current` : 'bg-gray-100 text-gray-700 hover:bg-gray-200'} disabled:opacity-50`}
                    >
                      {s}
                    </button>
                  ))}
                </div>
              </div>
            </div>
          </div>
        </div>
      )}
    </div>
  );
}
