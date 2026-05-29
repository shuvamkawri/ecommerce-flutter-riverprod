import { useState, useEffect } from 'react';
import { getDashboardStats } from '../api/apiClient';
import { Link } from 'react-router-dom';

const STATUS_COLORS = {
  pending:    'bg-yellow-100 text-yellow-800',
  processing: 'bg-blue-100   text-blue-800',
  shipped:    'bg-purple-100 text-purple-800',
  delivered:  'bg-green-100  text-green-800',
  cancelled:  'bg-red-100    text-red-800',
};

export default function Dashboard() {
  const [stats, setStats]   = useState(null);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    getDashboardStats()
      .then(({ data }) => setStats(data))
      .finally(() => setLoading(false));
  }, []);

  if (loading) return <div className="text-center py-20 text-gray-400">Loading…</div>;

  const cards = [
    { label: 'Total Revenue',  value: `$${stats.totalRevenue.toLocaleString('en', { minimumFractionDigits: 2 })}`, icon: '💰', color: 'text-green-600',  bg: 'bg-green-50'  },
    { label: 'Total Orders',   value: stats.totalOrders,   icon: '🛒', color: 'text-blue-600',   bg: 'bg-blue-50'   },
    { label: 'Total Products', value: stats.totalProducts, icon: '📦', color: 'text-purple-600', bg: 'bg-purple-50' },
    { label: 'Total Users',    value: stats.totalUsers,    icon: '👥', color: 'text-orange-600', bg: 'bg-orange-50' },
  ];

  return (
    <div className="space-y-8">
      <div>
        <h2 className="text-2xl font-bold text-gray-900">Dashboard</h2>
        <p className="text-gray-500 text-sm mt-1">Welcome back! Here's what's happening in your store.</p>
      </div>

      <div className="grid grid-cols-1 sm:grid-cols-2 xl:grid-cols-4 gap-5">
        {cards.map(({ label, value, icon, color, bg }) => (
          <div key={label} className="card flex items-center gap-4">
            <div className={`w-12 h-12 rounded-xl flex items-center justify-center text-2xl ${bg}`}>{icon}</div>
            <div>
              <p className="text-sm text-gray-500">{label}</p>
              <p className={`text-2xl font-bold ${color}`}>{value}</p>
            </div>
          </div>
        ))}
      </div>

      <div className="card">
        <div className="flex items-center justify-between mb-5">
          <h3 className="text-lg font-semibold">Recent Orders</h3>
          <Link to="/orders" className="text-sm text-indigo-600 hover:underline">View all →</Link>
        </div>

        {stats.recentOrders.length === 0 ? (
          <p className="text-gray-400 text-sm py-8 text-center">No orders yet.</p>
        ) : (
          <div className="overflow-x-auto">
            <table className="min-w-full text-sm">
              <thead>
                <tr className="border-b border-gray-100">
                  <th className="text-left py-3 pr-4 font-medium text-gray-500">Order ID</th>
                  <th className="text-left py-3 pr-4 font-medium text-gray-500">Customer</th>
                  <th className="text-left py-3 pr-4 font-medium text-gray-500">Total</th>
                  <th className="text-left py-3 pr-4 font-medium text-gray-500">Status</th>
                  <th className="text-left py-3     font-medium text-gray-500">Date</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-gray-50">
                {stats.recentOrders.map((o) => (
                  <tr key={o.id} className="hover:bg-gray-50">
                    <td className="py-3 pr-4 font-mono text-xs text-gray-500">{String(o.id).slice(-8)}</td>
                    <td className="py-3 pr-4 font-medium">{o.userId?.firstName} {o.userId?.lastName}</td>
                    <td className="py-3 pr-4">${o.total.toFixed(2)}</td>
                    <td className="py-3 pr-4">
                      <span className={`badge ${STATUS_COLORS[o.status] || 'bg-gray-100 text-gray-700'}`}>{o.status}</span>
                    </td>
                    <td className="py-3 text-gray-500">{new Date(o.createdAt).toLocaleDateString()}</td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        )}
      </div>
    </div>
  );
}
