/**
 * MRIT Hub Authentication Service
 * Centralized authentication management for all MRIT Hub interfaces
 */

class MRITAuthService {
    constructor(config = {}) {
        this.API_BASE = config.apiBase || '/api/v1';
        this.LOGIN_URL = config.loginUrl || '/index.html';
        this.callbacks = {
            onLogin: [],
            onLogout: [],
            onTokenRefresh: [],
            onAuthError: []
        };
        
        // Auto-refresh token setup
        this.refreshInterval = null;
        this.setupTokenRefresh();
    }

    /**
     * Initialize authentication service
     */
    async init() {
        const token = this.getToken();
        if (token) {
            try {
                const user = await this.validateToken();
                if (user) {
                    this.triggerCallback('onLogin', user);
                    return user;
                }
            } catch (error) {
                console.warn('Token validation failed:', error);
                this.clearTokens();
            }
        }
        return null;
    }

    /**
     * Login with email and password
     */
    async login(email, password) {
        try {
            const response = await fetch(`${this.API_BASE}/auth/login`, {
                method: 'POST',
                headers: { 'Content-Type': 'application/json' },
                body: JSON.stringify({ email, password })
            });

            if (!response.ok) {
                const error = await response.json();
                throw new Error(error.message || 'Login failed');
            }

            const data = await response.json();
            
            // Store tokens
            localStorage.setItem('accessToken', data.accessToken);
            localStorage.setItem('refreshToken', data.refreshToken);
            localStorage.setItem('user', JSON.stringify(data.user));
            
            // Setup auto-refresh
            this.setupTokenRefresh();
            
            // Trigger callbacks
            this.triggerCallback('onLogin', data.user);
            
            return data.user;
        } catch (error) {
            this.triggerCallback('onAuthError', error);
            throw error;
        }
    }

    /**
     * Logout user
     */
    async logout() {
        try {
            const token = this.getToken();
            if (token) {
                await fetch(`${this.API_BASE}/auth/logout`, {
                    method: 'POST',
                    headers: { 'Authorization': `Bearer ${token}` }
                });
            }
        } catch (error) {
            console.warn('Logout API call failed:', error);
        } finally {
            this.clearTokens();
            this.triggerCallback('onLogout');
        }
    }

    /**
     * Get current user
     */
    getCurrentUser() {
        const userStr = localStorage.getItem('user');
        return userStr ? JSON.parse(userStr) : null;
    }

    /**
     * Get access token
     */
    getToken() {
        return localStorage.getItem('accessToken');
    }

    /**
     * Get refresh token
     */
    getRefreshToken() {
        return localStorage.getItem('refreshToken');
    }

    /**
     * Check if user is authenticated
     */
    isAuthenticated() {
        return !!this.getToken();
    }

    /**
     * Validate current token
     */
    async validateToken() {
        const token = this.getToken();
        if (!token) return null;

        try {
            const response = await fetch(`${this.API_BASE}/auth/me`, {
                headers: { 'Authorization': `Bearer ${token}` }
            });

            if (!response.ok) {
                throw new Error('Token validation failed');
            }

            const user = await response.json();
            localStorage.setItem('user', JSON.stringify(user));
            return user;
        } catch (error) {
            this.clearTokens();
            throw error;
        }
    }

    /**
     * Refresh access token
     */
    async refreshToken() {
        const refreshToken = this.getRefreshToken();
        if (!refreshToken) {
            throw new Error('No refresh token available');
        }

        try {
            const response = await fetch(`${this.API_BASE}/auth/refresh`, {
                method: 'POST',
                headers: { 'Content-Type': 'application/json' },
                body: JSON.stringify({ refreshToken })
            });

            if (!response.ok) {
                throw new Error('Token refresh failed');
            }

            const data = await response.json();
            
            // Update tokens
            localStorage.setItem('accessToken', data.accessToken);
            localStorage.setItem('refreshToken', data.refreshToken);
            
            this.triggerCallback('onTokenRefresh', data);
            return data.accessToken;
        } catch (error) {
            this.clearTokens();
            this.triggerCallback('onAuthError', error);
            throw error;
        }
    }

    /**
     * Make authenticated API request
     */
    async apiRequest(url, options = {}) {
        const token = this.getToken();
        if (!token) {
            throw new Error('No authentication token');
        }

        const config = {
            ...options,
            headers: {
                'Authorization': `Bearer ${token}`,
                'Content-Type': 'application/json',
                ...options.headers
            }
        };

        try {
            const response = await fetch(url, config);
            
            // Handle token expiration
            if (response.status === 401) {
                try {
                    await this.refreshToken();
                    // Retry with new token
                    config.headers['Authorization'] = `Bearer ${this.getToken()}`;
                    return await fetch(url, config);
                } catch (refreshError) {
                    this.redirectToLogin();
                    throw refreshError;
                }
            }

            return response;
        } catch (error) {
            this.triggerCallback('onAuthError', error);
            throw error;
        }
    }

    /**
     * Require authentication (redirect if not authenticated)
     */
    async requireAuth() {
        if (!this.isAuthenticated()) {
            this.redirectToLogin();
            return null;
        }

        try {
            return await this.validateToken();
        } catch (error) {
            this.redirectToLogin();
            return null;
        }
    }

    /**
     * Redirect to login page
     */
    redirectToLogin() {
        window.location.href = this.LOGIN_URL;
    }

    /**
     * Clear stored tokens
     */
    clearTokens() {
        localStorage.removeItem('accessToken');
        localStorage.removeItem('refreshToken');
        localStorage.removeItem('user');
        
        if (this.refreshInterval) {
            clearInterval(this.refreshInterval);
            this.refreshInterval = null;
        }
    }

    /**
     * Setup automatic token refresh
     */
    setupTokenRefresh() {
        if (this.refreshInterval) {
            clearInterval(this.refreshInterval);
        }

        // Refresh token every 10 minutes
        this.refreshInterval = setInterval(async () => {
            try {
                await this.refreshToken();
            } catch (error) {
                console.warn('Auto token refresh failed:', error);
                this.redirectToLogin();
            }
        }, 10 * 60 * 1000);
    }

    /**
     * Add event listener
     */
    on(event, callback) {
        if (this.callbacks[event]) {
            this.callbacks[event].push(callback);
        }
    }

    /**
     * Remove event listener
     */
    off(event, callback) {
        if (this.callbacks[event]) {
            const index = this.callbacks[event].indexOf(callback);
            if (index > -1) {
                this.callbacks[event].splice(index, 1);
            }
        }
    }

    /**
     * Trigger callback
     */
    triggerCallback(event, data) {
        if (this.callbacks[event]) {
            this.callbacks[event].forEach(callback => {
                try {
                    callback(data);
                } catch (error) {
                    console.error(`Callback error for ${event}:`, error);
                }
            });
        }
    }

    /**
     * Check user role
     */
    hasRole(role) {
        const user = this.getCurrentUser();
        return user && user.role === role;
    }

    /**
     * Check if user is admin
     */
    isAdmin() {
        return this.hasRole('ADMIN');
    }

    /**
     * Check if user is faculty
     */
    isFaculty() {
        return this.hasRole('FACULTY');
    }

    /**
     * Get user display name
     */
    getUserDisplayName() {
        const user = this.getCurrentUser();
        return user ? user.email : 'Unknown User';
    }

    /**
     * Get faculty ID for current user
     */
    getFacultyId() {
        const user = this.getCurrentUser();
        return user ? user.facultyId : null;
    }
}

// Create global instance
window.MRITAuth = new MRITAuthService();

// Export for module systems
if (typeof module !== 'undefined' && module.exports) {
    module.exports = MRITAuthService;
}