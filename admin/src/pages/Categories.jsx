import { useState, useEffect } from 'react';
import { getCategories, createCategory, updateCategory, deleteCategory } from '../api/apiClient';

const EMPTY = { name: '', label: '', image: '' };

export default function Categories() {
  const [cats, setCats]       = useState([]);
  const [loading, setLoading] = useState(true);
  const [modal, setModal]     = useState(null); // null | 'new' | categoryObj
  const [form, setForm]       = useState(EMPTY);
  const [saving, setSaving]   = useState(false);
  const [error, setError]     = useState('');

  const load = () => {
    setLoading(true);
    getCategories().then(({ data }) => setCats(data)).finally(() => setLoading(false));
  };

  useEffect(() => { load(); }, []);

  const openNew  = () => { setForm(EMPTY);      setError(''); setModal('new'); };
  const openEdit = (c) => { setForm({ name: c.name, label: c.label, image: c.image || '' }); setError(''); setModal(c); };

  const handleSave = async (e) => {
    e.preventDefault();
    setSaving(true);
    setError('');
    try {
      if (modal === 'new') await createCategory(form);
      else                 await updateCategory(modal.id, form);
      setModal(null);
      load();
    } catch (err) {
      setError(err.response?.data?.message || 'Save failed');
    } finally {
      setSaving(false);
    }
  };

  const handleDelete = async (id) => {
    if (!confirm('Delete this category?')) return;
    await deleteCategory(id);
    load();
  };

  return (
    <div className="space-y-6">
      <div className="flex items-center justify-between">
        <div>
          <h2 className="text-2xl font-bold text-gray-900">Categories</h2>
          <p className="text-gray-500 text-sm mt-1">{cats.length} categories</p>
        </div>
        <button onClick={openNew} className="btn-primary">+ Add Category</button>
      </div>

      <div className="card">
        {loading ? (
          <div className="py-20 text-center text-gray-400">Loading…</div>
        ) : cats.length === 0 ? (
          <div className="py-20 text-center text-gray-400">No categories yet.</div>
        ) : (
          <div className="grid grid-cols-1 sm:grid-cols-2 md:grid-cols-3 gap-4">
            {cats.map((c) => (
              <div key={c.id} className="flex items-center justify-between p-4 border border-gray-100 rounded-xl hover:border-indigo-200 transition-colors">
                <div className="flex items-center gap-3">
                  {c.image ? (
                    <img src={c.image} alt={c.label} className="w-10 h-10 rounded-lg object-cover" onError={e => e.target.style.display='none'} />
                  ) : (
                    <div className="w-10 h-10 rounded-lg bg-indigo-50 flex items-center justify-center text-lg">🏷️</div>
                  )}
                  <div>
                    <p className="font-medium text-gray-900">{c.label}</p>
                    <p className="text-xs text-gray-500">{c.name}</p>
                  </div>
                </div>
                <div className="flex gap-2">
                  <button onClick={() => openEdit(c)} className="text-sm text-indigo-600 hover:underline">Edit</button>
                  <button onClick={() => handleDelete(c.id)} className="text-sm text-red-600 hover:underline">Del</button>
                </div>
              </div>
            ))}
          </div>
        )}
      </div>

      {modal && (
        <div className="fixed inset-0 bg-black/40 flex items-center justify-center z-50 p-4">
          <div className="bg-white rounded-2xl shadow-xl w-full max-w-md p-6">
            <h3 className="text-lg font-semibold mb-5">{modal === 'new' ? 'New Category' : 'Edit Category'}</h3>
            {error && <div className="bg-red-50 text-red-700 border border-red-200 rounded-lg px-4 py-2 text-sm mb-4">{error}</div>}
            <form onSubmit={handleSave} className="space-y-4">
              <div>
                <label className="block text-sm font-medium text-gray-700 mb-1.5">Name (slug) <span className="text-red-500">*</span></label>
                <input className="input" value={form.name} onChange={e => setForm(f => ({ ...f, name: e.target.value }))} required placeholder="smartphones" />
              </div>
              <div>
                <label className="block text-sm font-medium text-gray-700 mb-1.5">Label <span className="text-red-500">*</span></label>
                <input className="input" value={form.label} onChange={e => setForm(f => ({ ...f, label: e.target.value }))} required placeholder="Smartphones" />
              </div>
              <div>
                <label className="block text-sm font-medium text-gray-700 mb-1.5">Image URL</label>
                <input className="input" type="url" value={form.image} onChange={e => setForm(f => ({ ...f, image: e.target.value }))} placeholder="https://…" />
              </div>
              <div className="flex gap-3 pt-2">
                <button type="submit" className="btn-primary flex-1" disabled={saving}>{saving ? 'Saving…' : 'Save'}</button>
                <button type="button" onClick={() => setModal(null)} className="btn-secondary flex-1">Cancel</button>
              </div>
            </form>
          </div>
        </div>
      )}
    </div>
  );
}
