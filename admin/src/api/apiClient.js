import axios from 'axios';

const BASE_URL = import.meta.env.VITE_API_URL || 'http://localhost:5000';

const api = axios.create({ baseURL: BASE_URL, timeout: 15000 });

api.interceptors.request.use((config) => {
  const token = localStorage.getItem('adminToken');
  if (token) config.headers.Authorization = `Bearer ${token}`;
  return config;
});

api.interceptors.response.use(
  (res) => res,
  (err) => {
    if (err.response?.status === 401) {
      localStorage.removeItem('adminToken');
      localStorage.removeItem('adminUser');
      window.location.href = '/login';
    }
    return Promise.reject(err);
  }
);

export default api;

// ── Auth ───────────────────────────────────────────────────────────────────
export const login = (data)    => api.post('/auth/login', data);

// ── Products ──────────────────────────────────────────────────────────────
export const getProducts       = (params) => api.get('/products', { params });
export const getProduct        = (id)     => api.get(`/products/${id}`);
export const createProduct     = (data)   => api.post('/products', data);
export const updateProduct     = (id, d)  => api.put(`/products/${id}`, d);
export const deleteProduct     = (id)     => api.delete(`/products/${id}`);

// ── Categories ────────────────────────────────────────────────────────────
export const getCategories     = ()       => api.get('/categories');
export const createCategory    = (data)   => api.post('/categories', data);
export const updateCategory    = (id, d)  => api.put(`/categories/${id}`, d);
export const deleteCategory    = (id)     => api.delete(`/categories/${id}`);

// ── Orders ────────────────────────────────────────────────────────────────
export const getOrders         = (params) => api.get('/orders', { params });
export const getOrder          = (id)     => api.get(`/orders/${id}`);
export const updateOrderStatus = (id, s)  => api.patch(`/orders/${id}/status`, { status: s });

// ── Users ─────────────────────────────────────────────────────────────────
export const getUsers          = (params) => api.get('/users', { params });
export const getUser           = (id)     => api.get(`/users/${id}`);
export const updateUser        = (id, d)  => api.put(`/users/${id}`, d);
export const deleteUser        = (id)     => api.delete(`/users/${id}`);

// ── Dashboard ─────────────────────────────────────────────────────────────
export const getDashboardStats = ()       => api.get('/users/dashboard/stats');
