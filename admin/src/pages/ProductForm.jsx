import { useState, useEffect } from 'react';
import { useNavigate, useParams } from 'react-router-dom';
import { getProduct, createProduct, updateProduct, getCategories } from '../api/apiClient';

const EMPTY = { title: '', description: '', price: '', discountPercentage: '0', stock: '', brand: '', category: '', thumbnail: '', images: '' };

export default function ProductForm() {
  const { id }      = useParams();
  const navigate    = useNavigate();
  const isEdit      = !!id && id !== 'new';
  const [form, setForm]         = useState(EMPTY);
  const [categories, setCategories] = useState([]);
  const [loading, setLoading]   = useState(false);
  const [saving, setSaving]     = useState(false);
  const [error, setError]       = useState('');

  useEffect(() => {
    getCategories().then(({ data }) => setCategories(data));
    if (isEdit) {
      setLoading(true);
      getProduct(id).then(({ data }) => {
        setForm({ ...data, images: data.images?.join(', ') || '', price: String(data.price), discountPercentage: String(data.discountPercentage), stock: String(data.stock) });
      }).finally(() => setLoading(false));
    }
  }, [id, isEdit]);

  const set = (k) => (e) => setForm(f => ({ ...f, [k]: e.target.value }));

  const handleSubmit = async (e) => {
    e.preventDefault();
    setSaving(true);
    setError('');
    try {
      const payload = {
        ...form,
        price:              parseFloat(form.price),
        discountPercentage: parseFloat(form.discountPercentage) || 0,
        stock:              parseInt(form.stock),
        images:             form.images.split(',').map(s => s.trim()).filter(Boolean),
      };
      if (isEdit) await updateProduct(id, payload);
      else        await createProduct(payload);
      navigate('/products');
    } catch (err) {
      setError(err.response?.data?.message || 'Save failed');
    } finally {
      setSaving(false);
    }
  };

  if (loading) return <div className="py-20 text-center text-gray-400">Loading…</div>;

  return (
    <div className="max-w-2xl space-y-6">
      <div className="flex items-center gap-3">
        <button onClick={() => navigate('/products')} className="text-gray-400 hover:text-gray-600 text-lg">←</button>
        <div>
          <h2 className="text-2xl font-bold text-gray-900">{isEdit ? 'Edit Product' : 'New Product'}</h2>
        </div>
      </div>

      {error && <div className="bg-red-50 text-red-700 border border-red-200 rounded-lg px-4 py-3 text-sm">{error}</div>}

      <form onSubmit={handleSubmit} className="card space-y-5">
        <Field label="Title" required>
          <input className="input" value={form.title} onChange={set('title')} required placeholder="iPhone 15 Pro Max" />
        </Field>

        <Field label="Description" required>
          <textarea className="input" rows={3} value={form.description} onChange={set('description')} required placeholder="Short description…" />
        </Field>

        <div className="grid grid-cols-2 gap-4">
          <Field label="Price ($)" required>
            <input className="input" type="number" step="0.01" min="0" value={form.price} onChange={set('price')} required placeholder="999.99" />
          </Field>
          <Field label="Discount (%)">
            <input className="input" type="number" step="0.1" min="0" max="100" value={form.discountPercentage} onChange={set('discountPercentage')} placeholder="0" />
          </Field>
        </div>

        <div className="grid grid-cols-2 gap-4">
          <Field label="Stock" required>
            <input className="input" type="number" min="0" value={form.stock} onChange={set('stock')} required placeholder="50" />
          </Field>
          <Field label="Brand">
            <input className="input" value={form.brand} onChange={set('brand')} placeholder="Apple" />
          </Field>
        </div>

        <Field label="Category" required>
          <select className="input" value={form.category} onChange={set('category')} required>
            <option value="">Select category…</option>
            {categories.map(c => (
              <option key={c.name || c} value={c.name || c}>{c.label || c}</option>
            ))}
          </select>
        </Field>

        <Field label="Thumbnail URL">
          <input className="input" type="url" value={form.thumbnail} onChange={set('thumbnail')} placeholder="https://…" />
          {form.thumbnail && <img src={form.thumbnail} alt="" className="mt-2 h-20 w-20 object-cover rounded-lg" onError={e => e.target.style.display='none'} />}
        </Field>

        <Field label="Image URLs" hint="Comma-separated URLs">
          <textarea className="input" rows={2} value={form.images} onChange={set('images')} placeholder="https://img1.jpg, https://img2.jpg" />
        </Field>

        <div className="flex gap-3 pt-2">
          <button type="submit" className="btn-primary" disabled={saving}>{saving ? 'Saving…' : (isEdit ? 'Update Product' : 'Create Product')}</button>
          <button type="button" onClick={() => navigate('/products')} className="btn-secondary">Cancel</button>
        </div>
      </form>
    </div>
  );
}

function Field({ label, children, required, hint }) {
  return (
    <div>
      <label className="block text-sm font-medium text-gray-700 mb-1.5">
        {label} {required && <span className="text-red-500">*</span>}
        {hint && <span className="text-gray-400 font-normal ml-1">({hint})</span>}
      </label>
      {children}
    </div>
  );
}
