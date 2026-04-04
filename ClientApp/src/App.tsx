import React, { JSX, useState, useEffect } from 'react';
import './App.css';

interface WeatherData {
    date: string;
    temperatureC: number;
    temperatureF: number;
    summary: string;
}

export default function App(): JSX.Element {
    const [weather, setWeather] = useState<WeatherData[] | null>(null);
    const [loading, setLoading] = useState(true);
    const [error, setError] = useState<string | null>(null);

    useEffect(() => {
        fetchWeather();
    }, []);

    const fetchWeather = async () => {
        try {
            setLoading(true);
            const response = await fetch('/api/WeatherForecast');
            if (!response.ok) throw new Error('Failed to fetch weather data');
            const data = await response.json();
            setWeather(data);
            setError(null);
        } catch (err) {
            setError(err instanceof Error ? err.message : 'An error occurred');
            setWeather(null);
        } finally {
            setLoading(false);
        }
    };

    return (
        <div className="container">
            <header className="header">
                <h1>Welcome to React with ASP.NET Core!</h1>
                <p>This is a full-stack application with a React frontend and ASP.NET Core backend.</p>
            </header>

            <main className="main">
                <section className="weather-section">
                    <h2>Weather Forecast</h2>
                    <button onClick={fetchWeather} disabled={loading}>
                        {loading ? 'Loading...' : 'Refresh Weather'}
                    </button>

                    {error && <div className="error">Error: {error}</div>}

                    {loading && <p>Loading weather data...</p>}

                    {weather && (
                        <div className="weather-grid">
                            {weather.map((day, index) => (
                                <div key={index} className="weather-card">
                                    <h3>{new Date(day.date).toLocaleDateString()}</h3>
                                    <p className="temp-c">{day.temperatureC}°C</p>
                                    <p className="temp-f">{day.temperatureF}°F</p>
                                    <p className="summary">{day.summary}</p>
                                </div>
                            ))}
                        </div>
                    )}
                </section>
            </main>
        </div>
    );
}