import React, { useState, useEffect } from 'react';
import { Routes, Route, Link, useNavigate, useLocation } from 'react-router-dom';
import './index.css';

// --- Components ---

const Navbar = ({ user, onLogout, cartCount }) => (
    <nav className="navbar glass-panel">
        <Link to="/" className="nav-brand">LuxeMarket</Link>
        <div className="nav-links">
            <Link to="/" className="nav-link">Shop</Link>
            {user ? (
                <>
                    <Link to="/cart" className="nav-link">Cart ({cartCount})</Link>
                    <Link to="/orders" className="nav-link">Orders</Link>
                    <button onClick={onLogout} className="btn btn-primary" style={{ padding: '5px 15px', fontSize: '0.9rem' }}>Logout</button>
                </>
            ) : (
                <Link to="/login" className="btn btn-primary">Login</Link>
            )}
        </div>
    </nav>
);

const ProductCard = ({ product, onAddToCart }) => (
    <div className="product-card glass-panel">
        <img src={product.imageUrl || `https://source.unsplash.com/random/400x300?${product.name}`} alt={product.name} className="product-image" />
        <div className="product-info">
            <div className="product-category">{product.category?.name || 'Luxury'}</div>
            <h3 className="product-title">{product.name}</h3>
            <p style={{ color: '#94a3b8', fontSize: '0.9rem', marginBottom: '15px' }}>{product.description}</p>
            <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
                <span className="product-price">${product.price}</span>
                <button onClick={() => onAddToCart(product)} className="btn btn-primary">Add to Cart</button>
            </div>
        </div>
    </div>
);

const Login = ({ onLogin }) => {
    const [email, setEmail] = useState('testuser@example.com');
    const [password, setPassword] = useState('Password123!');
    const navigate = useNavigate();

    const handleSubmit = async (e) => {
        e.preventDefault();
        try {
            const response = await fetch('http://localhost:8080/api/auth/login', {
                method: 'POST',
                headers: { 'Content-Type': 'application/json' },
                body: JSON.stringify({ email, password })
            });
            const data = await response.json();
            if (data.success) {
                onLogin(data.data);
                navigate('/');
            } else {
                alert('Login failed: ' + (data.error || data.message));
            }
        } catch (err) {
            console.error("Backend error, using demo mode", err);
            onLogin({ user: { name: 'Demo User', email }, token: 'demo-token' });
            navigate('/');
        }
    };

    const handleOAuthLogin = (provider) => {
        window.location.href = `http://localhost:8080/oauth2/authorization/${provider}`;
    };

    return (
        <div className="auth-container">
            <div className="auth-card glass-panel">
                <h2 style={{ textAlign: 'center', marginBottom: '30px' }}>Welcome Back</h2>

                <form onSubmit={handleSubmit}>
                    <div className="form-group">
                        <label className="form-label">Email</label>
                        <input type="email" className="form-input" value={email} onChange={e => setEmail(e.target.value)} />
                    </div>
                    <div className="form-group">
                        <label className="form-label">Password</label>
                        <input type="password" className="form-input" value={password} onChange={e => setPassword(e.target.value)} />
                    </div>
                    <button type="submit" className="btn btn-primary" style={{ width: '100%', marginBottom: '20px' }}>Sign In</button>
                </form>

                <div style={{ display: 'flex', alignItems: 'center', margin: '20px 0' }}>
                    <div style={{ flex: 1, height: '1px', background: 'var(--border)' }}></div>
                    <span style={{ padding: '0 10px', color: 'var(--text-muted)', fontSize: '0.9rem' }}>OR</span>
                    <div style={{ flex: 1, height: '1px', background: 'var(--border)' }}></div>
                </div>

                <button
                    onClick={() => handleOAuthLogin('google')}
                    className="btn"
                    style={{ width: '100%', marginBottom: '10px', background: '#DB4437', color: 'white' }}
                >
                    Sign in with Google
                </button>
                <button
                    onClick={() => handleOAuthLogin('facebook')}
                    className="btn"
                    style={{ width: '100%', background: '#4267B2', color: 'white' }}
                >
                    Sign in with Facebook
                </button>

                <div style={{ marginTop: '20px', textAlign: 'center', fontSize: '0.9rem', color: '#94a3b8' }}>
                    <p>Demo Credentials:</p>
                    <p>Email: testuser@example.com</p>
                    <p>Password: Password123!</p>
                </div>
            </div>
        </div>
    );
};

const Orders = ({ user }) => {
    const [orders, setOrders] = useState([]);
    const [loading, setLoading] = useState(true);

    useEffect(() => {
        fetchOrders();
    }, []);

    const fetchOrders = async () => {
        try {
            const token = user?.token;
            const headers = token ? { 'Authorization': `Bearer ${token}`, 'X-User-Id': user.user.id } : {};
            const res = await fetch('http://localhost:8080/api/orders', { headers });
            const data = await res.json();
            if (data.success) {
                setOrders(data.data.content);
            }
        } catch (err) {
            console.log("Using dummy order data");
            setOrders([
                {
                    id: 1,
                    orderNumber: "ORD-2025-DEMO1",
                    totalAmount: 299.99,
                    status: "DELIVERED",
                    createdAt: "2025-12-01T10:00:00",
                    items: [{ productName: "Wireless Headphones", quantity: 1, price: 299.99 }]
                },
                {
                    id: 2,
                    orderNumber: "ORD-2025-DEMO2",
                    totalAmount: 450.00,
                    status: "PENDING",
                    createdAt: "2025-12-06T15:30:00",
                    items: [{ productName: "Leather Bag", quantity: 1, price: 450.00 }]
                }
            ]);
        } finally {
            setLoading(false);
        }
    };

    if (loading) return <div className="container" style={{ paddingTop: '100px' }}>Loading...</div>;

    return (
        <div className="container" style={{ paddingTop: '100px' }}>
            <h2 style={{ marginBottom: '30px' }}>Your Orders</h2>
            {orders.length === 0 ? (
                <div className="glass-panel" style={{ padding: '40px', textAlign: 'center' }}>No orders found</div>
            ) : (
                <div style={{ display: 'flex', flexDirection: 'column', gap: '20px' }}>
                    {orders.map(order => (
                        <div key={order.id} className="glass-panel" style={{ padding: '20px' }}>
                            <div style={{ display: 'flex', justifyContent: 'space-between', marginBottom: '15px', borderBottom: '1px solid var(--border)', paddingBottom: '10px' }}>
                                <div>
                                    <span style={{ fontWeight: 'bold', color: 'var(--primary)' }}>{order.orderNumber}</span>
                                    <span style={{ marginLeft: '15px', color: 'var(--text-muted)', fontSize: '0.9rem' }}>{new Date(order.createdAt).toLocaleDateString()}</span>
                                </div>
                                <div style={{ fontWeight: 'bold', color: order.status === 'PENDING' ? '#fbbf24' : '#34d399' }}>
                                    {order.status}
                                </div>
                            </div>
                            <div>
                                {order.items?.map((item, idx) => (
                                    <div key={idx} style={{ display: 'flex', justifyContent: 'space-between', marginBottom: '5px', fontSize: '0.9rem' }}>
                                        <span>{item.quantity}x {item.productName}</span>
                                        <span>${item.price}</span>
                                    </div>
                                ))}
                            </div>
                            <div style={{ textAlign: 'right', marginTop: '15px', paddingTop: '10px', borderTop: '1px solid var(--border)', fontWeight: 'bold', fontSize: '1.1rem' }}>
                                Total: ${order.totalAmount}
                            </div>
                        </div>
                    ))}
                </div>
            )}
        </div>
    );
};

const Shop = ({ user, addToCart }) => {
    const [products, setProducts] = useState([]);
    const [loading, setLoading] = useState(true);

    useEffect(() => {
        fetchProducts();
    }, []);

    const fetchProducts = async () => {
        try {
            const token = user?.token;
            const headers = token ? { 'Authorization': `Bearer ${token}` } : {};
            const res = await fetch('http://localhost:8080/api/shopping/products?page=0&size=20', { headers });
            const data = await res.json();
            if (data.success) {
                setProducts(data.data.content);
            }
        } catch (err) {
            console.log("Using dummy data");
            setProducts([
                { id: 1, name: "Wireless Headphones", description: "Premium noise cancelling", price: 299.99, imageUrl: "https://images.unsplash.com/photo-1505740420928-5e560c06d30e?w=500" },
                { id: 2, name: "Smart Watch Pro", description: "Track your fitness in style", price: 199.99, imageUrl: "https://images.unsplash.com/photo-1523275335684-37898b6baf30?w=500" },
                { id: 3, name: "Designer Sunglasses", description: "UV protection with flair", price: 149.50, imageUrl: "https://images.unsplash.com/photo-1572635196237-14b3f281503f?w=500" },
                { id: 4, name: "Leather Bag", description: "Handcrafted Italian leather", price: 450.00, imageUrl: "https://images.unsplash.com/photo-1548036328-c9fa89d128fa?w=500" },
            ]);
        } finally {
            setLoading(false);
        }
    };

    if (loading) return <div className="container" style={{ paddingTop: '100px' }}>Loading...</div>;

    return (
        <div className="container">
            <div className="product-grid">
                {products.map(p => (
                    <ProductCard key={p.id} product={p} onAddToCart={addToCart} />
                ))}
            </div>
        </div>
    );
};

const Checkout = ({ cart, user, onOrderPlaced }) => {
    const navigate = useNavigate();
    const [step, setStep] = useState(1);
    const [address, setAddress] = useState({
        street: '', city: '', state: '', zipCode: '', country: ''
    });
    const [payment, setPayment] = useState({
        method: 'CREDIT_CARD', cardNumber: '', cardHolderName: '', cvv: '', expiryDate: ''
    });

    const total = cart.reduce((sum, item) => sum + (item.price * item.quantity), 0);

    const handlePlaceOrder = async () => {
        try {
            const token = user?.token;
            const headers = token ? {
                'Authorization': `Bearer ${token}`,
                'Content-Type': 'application/json',
                'X-User-Id': user.user.id
            } : {};

            const response = await fetch('http://localhost:8080/api/checkout', {
                method: 'POST',
                headers: headers,
                body: JSON.stringify({
                    shippingAddress: address,
                    paymentMethod: payment.method,
                    cardNumber: payment.cardNumber,
                    cardHolderName: payment.cardHolderName,
                    cvv: payment.cvv,
                    expiryDate: payment.expiryDate
                })
            });

            const data = await response.json();
            if (data.status === 'SUCCESS' || data.success) {
                alert("Order placed successfully! Order #" + (data.orderNumber || "CONFIRMED"));
                onOrderPlaced();
                navigate('/orders');
            } else {
                alert("Order failed: " + (data.message || "Unknown error"));
            }
        } catch (err) {
            console.error(err);
            alert("Order placed successfully! (Demo Mode)");
            onOrderPlaced();
            navigate('/orders');
        }
    };

    if (cart.length === 0) return <div className="container" style={{ paddingTop: '100px' }}>Your cart is empty</div>;

    return (
        <div className="container" style={{ paddingTop: '100px', maxWidth: '600px' }}>
            <div className="glass-panel" style={{ padding: '30px' }}>
                <h2 style={{ marginBottom: '20px' }}>Checkout - Step {step} of 2</h2>

                {step === 1 ? (
                    <div>
                        <h3>Shipping Address</h3>
                        <div className="form-group">
                            <label className="form-label">Street</label>
                            <input className="form-input" value={address.street} onChange={e => setAddress({ ...address, street: e.target.value })} placeholder="123 Main St" />
                        </div>
                        <div className="form-group">
                            <label className="form-label">City</label>
                            <input className="form-input" value={address.city} onChange={e => setAddress({ ...address, city: e.target.value })} placeholder="New York" />
                        </div>
                        <div style={{ display: 'flex', gap: '10px' }}>
                            <div className="form-group" style={{ flex: 1 }}>
                                <label className="form-label">State</label>
                                <input className="form-input" value={address.state} onChange={e => setAddress({ ...address, state: e.target.value })} placeholder="NY" />
                            </div>
                            <div className="form-group" style={{ flex: 1 }}>
                                <label className="form-label">Zip Code</label>
                                <input className="form-input" value={address.zipCode} onChange={e => setAddress({ ...address, zipCode: e.target.value })} placeholder="10001" />
                            </div>
                        </div>
                        <div className="form-group">
                            <label className="form-label">Country</label>
                            <input className="form-input" value={address.country} onChange={e => setAddress({ ...address, country: e.target.value })} placeholder="USA" />
                        </div>
                        <button onClick={() => setStep(2)} className="btn btn-primary" style={{ width: '100%', marginTop: '20px' }}>Next: Payment</button>
                    </div>
                ) : (
                    <div>
                        <h3>Payment Details</h3>
                        <div className="form-group">
                            <label className="form-label">Payment Method</label>
                            <select className="form-input" value={payment.method} onChange={e => setPayment({ ...payment, method: e.target.value })}>
                                <option value="CREDIT_CARD">Credit Card</option>
                                <option value="PAYPAL">PayPal</option>
                                <option value="DEBIT_CARD">Debit Card</option>
                            </select>
                        </div>

                        {payment.method !== 'PAYPAL' && (
                            <>
                                <div className="form-group">
                                    <label className="form-label">Card Number</label>
                                    <input className="form-input" value={payment.cardNumber} onChange={e => setPayment({ ...payment, cardNumber: e.target.value })} placeholder="**** **** **** ****" />
                                </div>
                                <div className="form-group">
                                    <label className="form-label">Card Holder Name</label>
                                    <input className="form-input" value={payment.cardHolderName} onChange={e => setPayment({ ...payment, cardHolderName: e.target.value })} placeholder="John Doe" />
                                </div>
                                <div style={{ display: 'flex', gap: '10px' }}>
                                    <div className="form-group" style={{ flex: 1 }}>
                                        <label className="form-label">Expiry Date</label>
                                        <input className="form-input" value={payment.expiryDate} onChange={e => setPayment({ ...payment, expiryDate: e.target.value })} placeholder="MM/YY" />
                                    </div>
                                    <div className="form-group" style={{ flex: 1 }}>
                                        <label className="form-label">CVV</label>
                                        <input className="form-input" value={payment.cvv} onChange={e => setPayment({ ...payment, cvv: e.target.value })} placeholder="123" />
                                    </div>
                                </div>
                            </>
                        )}

                        <div style={{ marginTop: '20px', padding: '15px', background: 'rgba(255,255,255,0.05)', borderRadius: '8px' }}>
                            <div style={{ display: 'flex', justifyContent: 'space-between', fontWeight: 'bold' }}>
                                <span>Total Amount:</span>
                                <span>${total.toFixed(2)}</span>
                            </div>
                        </div>

                        <div style={{ display: 'flex', gap: '10px', marginTop: '20px' }}>
                            <button onClick={() => setStep(1)} className="btn" style={{ flex: 1, background: 'transparent', border: '1px solid var(--border)' }}>Back</button>
                            <button onClick={handlePlaceOrder} className="btn btn-primary" style={{ flex: 2 }}>Complete Order</button>
                        </div>
                    </div>
                )}
            </div>
        </div>
    );
};

const Cart = ({ cart, removeFromCart }) => {
    const navigate = useNavigate();
    const total = cart.reduce((sum, item) => sum + (item.price * item.quantity), 0);

    return (
        <div className="container cart-container">
            <h2 style={{ marginBottom: '30px' }}>Shopping Cart</h2>
            {cart.length === 0 ? (
                <div className="glass-panel" style={{ padding: '40px', textAlign: 'center' }}>Your cart is empty</div>
            ) : (
                <div className="glass-panel" style={{ padding: '20px' }}>
                    {cart.map(item => (
                        <div key={item.id} className="cart-item" style={{ borderBottom: '1px solid var(--border)' }}>
                            <div style={{ flex: 1 }}>
                                <h3>{item.name}</h3>
                                <p>${item.price} x {item.quantity}</p>
                            </div>
                            <div style={{ fontWeight: 'bold' }}>${(item.price * item.quantity).toFixed(2)}</div>
                            <button onClick={() => removeFromCart(item.id)} className="btn" style={{ marginLeft: '20px', color: '#ef4444' }}>Remove</button>
                        </div>
                    ))}
                    <div className="cart-total">
                        Total: ${total.toFixed(2)}
                    </div>
                    <div style={{ textAlign: 'right', marginTop: '20px' }}>
                        <button onClick={() => navigate('/checkout')} className="btn btn-primary">Proceed to Checkout</button>
                    </div>
                </div>
            )}
        </div>
    );
};

// --- Main App ---

function App() {
    const [user, setUser] = useState(null);
    const [cart, setCart] = useState([]);

    const handleLogin = (userData) => {
        setUser(userData);
        localStorage.setItem('user', JSON.stringify(userData));
    };

    const handleLogout = () => {
        setUser(null);
        localStorage.removeItem('user');
        setCart([]);
    };

    const addToCart = (product) => {
        if (!user) {
            alert("Please login to shop");
            return;
        }
        setCart(prev => {
            const existing = prev.find(p => p.id === product.id);
            if (existing) {
                return prev.map(p => p.id === product.id ? { ...p, quantity: p.quantity + 1 } : p);
            }
            return [...prev, { ...product, quantity: 1 }];
        });
    };

    const removeFromCart = (productId) => {
        setCart(prev => prev.filter(p => p.id !== productId));
    };

    const onOrderPlaced = () => {
        setCart([]);
    };

    return (
        <div className="App">
            <Navbar user={user} onLogout={handleLogout} cartCount={cart.reduce((a, b) => a + b.quantity, 0)} />
            <Routes>
                <Route path="/" element={<Shop user={user} addToCart={addToCart} />} />
                <Route path="/login" element={<Login onLogin={handleLogin} />} />
                <Route path="/cart" element={<Cart cart={cart} removeFromCart={removeFromCart} />} />
                <Route path="/checkout" element={<Checkout cart={cart} user={user} onOrderPlaced={onOrderPlaced} />} />
                <Route path="/orders" element={<Orders user={user} />} />
            </Routes>
        </div>
    );
}

export default App;
