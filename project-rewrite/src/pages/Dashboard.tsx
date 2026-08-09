import React from 'react';
import { useAuth } from '../context/AuthContext';

export function Dashboard() {
  const { user } = useAuth();

  return (
    <div className="min-h-screen bg-ivory p-6">
      <div className="max-w-6xl mx-auto">
        <div className="mb-8">
          <h1 className="text-4xl font-serif text-espresso mb-2">
            Good morning
          </h1>
          <p className="text-lg text-wine">
            Welcome to your Return Dashboard
          </p>
        </div>

        <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
          <div className="bg-white rounded-lg p-8 shadow-sm">
            <h2 className="text-2xl font-serif text-espresso mb-4">Return Index™</h2>
            <p className="text-gray-600">Complete your Identity Scan to begin</p>
          </div>

          <div className="bg-white rounded-lg p-8 shadow-sm">
            <h2 className="text-2xl font-serif text-espresso mb-4">Evidence of Her™</h2>
            <button className="bg-wine text-white px-4 py-2 rounded-lg font-sans">
              + Add Evidence
            </button>
          </div>

          <div className="bg-white rounded-lg p-8 shadow-sm">
            <h2 className="text-2xl font-serif text-espresso mb-4">Her Next 7™</h2>
            <p className="text-gray-600">Your weekly actions will appear here</p>
          </div>

          <div className="bg-white rounded-lg p-8 shadow-sm">
            <h2 className="text-2xl font-serif text-espresso mb-4">Return Timeline™</h2>
            <p className="text-gray-600">Your transformation journey visualized</p>
          </div>
        </div>
      </div>
    </div>
  );
}
