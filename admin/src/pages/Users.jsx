import { useState, useEffect, useCallback } from 'react';
import { getUsers, updateUser, deleteUser } from '../api/apiClient';

export default function Users() {
  const [data, setData]       = useState({ users: [], total: 0 });
  const [loading, setLoading] = useState(true);
  const [search, setSearch]   = useState('');
  const [page, setPage]       = useState(0);
  const [selected, setSelected] = useState(null);
  const limit = 10;

  const load = useCallback(() => {
    setLoading(true);
    getUsers({ limit, skip: page * limit }).then(({ data }) => setData(data)).finally(() => setLoading(false));
  }, [page]);

  useEffect(() => { load(); }, [load]);

  const handleRoleToggle = async (user) => {
    const newRole = user.role === 'admin' ? 'user' : 'admin';
    if (!confirm(`Change ${user.firstName}'s role to ${newRole}?`)) return;
    await updateUser(user.id, { role: newRole });
    load();
    setSelected(null);
  };

  const handleDelete = async (id) => {
    if (!confirm('Delete this user?')) return;
    await deleteUser(id);
    load();
    setSelected(null);
  };

  const filtered = search
    ? data.users.filter(u =>
        `${u.firstName} ${u.lastName} ${u.email}`.toLowerCase().includes(search.toLowerCase())
      )
    : data.users;

  return (
    <div className="space-y-6">
      <div className="flex items-center justify-between">
        <div>
          <h2 className="text-2xl font-bold text-gray-900">Users</h2>
          <p className="text-gray-500 text-sm mt-1">{data.total} registered users</p>
        </div>
      </div>

      <div className="card">
        <div className="mb-4">
          <input
            type="text"
            className="input max-w-xs"
            placeholder="Search users…"
            value={search}
            onChange={(e) => setSearch(e.target.value)}
          />
        </div>

        {loading ? (
          <div className="py-20 text-center text-gray-400">Loading…</div>
        ) : filtered.length === 0 ? (
          <div className="py-20 text-center text-gray-400">No users found.</div>
        ) : (
          <>
            <div className="overflow-x-auto">
              <table className="min-w-full text-sm">
                <thead>
                  <tr className="border-b border-gray-100">
                    <th className="text-left py-3 pr-4 font-medium text-gray-500">User</th>
                    <th className="text-left py-3 pr-4 font-medium text-gray-500">Email</th>
                    <th className="text-left py-3 pr-4 font-medium text-gray-500">Role</th>
                    <th className="text-left py-3 pr-4 font-medium text-gray-500">Joined</th>
                    <th className="text-right py-3     font-medium text-gray-500">Actions</th>
                  </tr>
                </thead>
                <tbody className="divide-y divide-gray-50">
                  {filtered.map((u) => (
                    <tr key={u.id} className="hover:bg-gray-50">
                      <td className="py-3 pr-4">
                        <div className="flex items-center gap-3">
                          <div className="w-8 h-8 rounded-full bg-indigo-100 flex items-center justify-center text-indigo-700 font-semibold text-xs">
                            {u.firstName?.[0]}{u.lastName?.[0]}
                          </div>
                          <p className="font-medium">{u.firstName} {u.lastName}</p>
                        </div>
                      </td>
                      <td className="py-3 pr-4 text-gray-600">{u.email}</td>
                      <td className="py-3 pr-4">
                        <span className={`badge ${u.role === 'admin' ? 'bg-indigo-100 text-indigo-700' : 'bg-gray-100 text-gray-600'}`}>{u.role}</span>
                      </td>
                      <td className="py-3 pr-4 text-gray-500">{new Date(u.createdAt).toLocaleDateString()}</td>
                      <td className="py-3 text-right">
                        <button onClick={() => setSelected(u)} className="text-indigo-600 hover:underline mr-4 text-sm">View</button>
                        <button onClick={() => handleDelete(u.id)} className="text-red-600 hover:underline text-sm">Delete</button>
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

      {selected && (
        <div className="fixed inset-0 bg-black/40 flex items-center justify-center z-50 p-4">
          <div className="bg-white rounded-2xl shadow-xl w-full max-w-sm p-6">
            <div className="flex items-start justify-between mb-5">
              <h3 className="text-lg font-semibold">User Detail</h3>
              <button onClick={() => setSelected(null)} className="text-gray-400 hover:text-gray-600 text-xl">×</button>
            </div>
            <div className="flex flex-col items-center text-center mb-5">
              <div className="w-16 h-16 rounded-full bg-indigo-100 flex items-center justify-center text-indigo-700 font-bold text-xl mb-3">
                {selected.firstName?.[0]}{selected.lastName?.[0]}
              </div>
              <p className="text-lg font-semibold">{selected.firstName} {selected.lastName}</p>
              <p className="text-sm text-gray-500">{selected.email}</p>
              <span className={`badge mt-2 ${selected.role === 'admin' ? 'bg-indigo-100 text-indigo-700' : 'bg-gray-100 text-gray-600'}`}>{selected.role}</span>
            </div>
            <div className="space-y-3">
              <button onClick={() => handleRoleToggle(selected)} className="w-full btn-secondary">
                Make {selected.role === 'admin' ? 'Regular User' : 'Admin'}
              </button>
              <button onClick={() => handleDelete(selected.id)} className="w-full btn-danger">Delete User</button>
            </div>
          </div>
        </div>
      )}
    </div>
  );
}
