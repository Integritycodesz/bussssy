import React, { useEffect, useState } from 'react';
import { useNavigate } from 'react-router-dom';
import AuthService from '../services/auth.service';
import { BarChart, Bar, XAxis, YAxis, CartesianGrid, Tooltip, Legend, ResponsiveContainer } from 'recharts';
import './Dashboard.css';

const Dashboard = () => {
    const navigate = useNavigate();
    const [user, setUser] = useState(undefined);

    // Mock Data for Charts
    const data = [
        { name: 'Class 1', Present: 40, Absent: 5 },
        { name: 'Class 2', Present: 35, Absent: 8 },
        { name: 'Class 3', Present: 42, Absent: 2 },
        { name: 'Class 4', Present: 38, Absent: 6 },
        { name: 'Class 5', Present: 45, Absent: 1 },
    ];

    useEffect(() => {
        const currentUser = AuthService.getCurrentUser();
        if (!currentUser) {
            navigate('/login');
        } else {
            setUser(currentUser);
        }
    }, [navigate]);

    const handleLogout = () => {
        AuthService.logout();
        navigate('/login');
    };

    if (!user) return null;

    return (
        <div className="dashboard-container">
            <nav className="navbar">
                <h1>GraminSync Admin</h1>
                <div className="user-info">
                    <span>Welcome, {user.teacher.name}</span>
                    <button onClick={handleLogout} className="btn-logout">Logout</button>
                </div>
            </nav>

            <main className="main-content">
                <div className="stats-grid">
                    <div className="stat-card">
                        <h3>Total Students</h3>
                        <p className="stat-value">250</p>
                    </div>
                    <div className="stat-card">
                        <h3>Avg Attendance</h3>
                        <p className="stat-value">88%</p>
                    </div>
                    <div className="stat-card">
                        <h3>Schools Active</h3>
                        <p className="stat-value">1</p>
                    </div>
                </div>

                <div className="chart-container">
                    <h2>Attendance by Class (Today)</h2>
                    <div style={{ width: '100%', height: 300 }}>
                        <ResponsiveContainer>
                            <BarChart data={data}>
                                <CartesianGrid strokeDasharray="3 3" />
                                <XAxis dataKey="name" />
                                <YAxis />
                                <Tooltip />
                                <Legend />
                                <Bar dataKey="Present" fill="#82ca9d" />
                                <Bar dataKey="Absent" fill="#8884d8" />
                            </BarChart>
                        </ResponsiveContainer>
                    </div>
                </div>
            </main>
        </div>
    );
};

export default Dashboard;
