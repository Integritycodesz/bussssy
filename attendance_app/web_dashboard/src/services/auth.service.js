import axios from 'axios';

const API_URL = 'http://localhost:5000/api/auth';

const login = async (employeeId, password) => {
    const response = await axios.post(`${API_URL}/login`, {
        employeeId,
        password,
    });

    if (response.data.token) {
        localStorage.setItem('user', JSON.stringify(response.data));
    }

    return response.data;
};

const logout = () => {
    localStorage.removeItem('user');
};

const getCurrentUser = () => {
    return JSON.parse(localStorage.getItem('user'));
};

const AuthService = {
    login,
    logout,
    getCurrentUser,
};

export default AuthService;
