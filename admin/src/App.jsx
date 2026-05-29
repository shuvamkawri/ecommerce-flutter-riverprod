import { Routes, Route, Navigate } from 'react-router-dom';
import ProtectedRoute from './components/ProtectedRoute';
import Layout        from './components/Layout';
import Login         from './pages/Login';
import Dashboard     from './pages/Dashboard';
import Products      from './pages/Products';
import ProductForm   from './pages/ProductForm';
import Categories    from './pages/Categories';
import Orders        from './pages/Orders';
import Users         from './pages/Users';

export default function App() {
  return (
    <Routes>
      <Route path="/login" element={<Login />} />
      <Route
        path="/*"
        element={
          <ProtectedRoute>
            <Layout>
              <Routes>
                <Route path="/"            element={<Dashboard />} />
                <Route path="/products"    element={<Products />} />
                <Route path="/products/new"   element={<ProductForm />} />
                <Route path="/products/:id"   element={<ProductForm />} />
                <Route path="/categories"  element={<Categories />} />
                <Route path="/orders"      element={<Orders />} />
                <Route path="/users"       element={<Users />} />
                <Route path="*"            element={<Navigate to="/" replace />} />
              </Routes>
            </Layout>
          </ProtectedRoute>
        }
      />
    </Routes>
  );
}
