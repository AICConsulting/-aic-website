import React from 'react';

export function IdentityScan() {
  return (
    <div className="min-h-screen bg-ivory p-6">
      <div className="max-w-2xl mx-auto">
        <h1 className="text-4xl font-serif text-espresso mb-8">
          Identity Scan™
        </h1>
        <div className="bg-white rounded-lg p-8 shadow-sm">
          <p className="text-gray-600">
            Choose a category to explore the relationship between your current life and the identity you're returning to.
          </p>
          <div className="mt-6 space-y-4">
            {[
              'Identity & Self-Trust',
              'Money',
              'Health & Body',
              'Home & Environment',
              'Work & Purpose',
              'Relationships & Boundaries',
              'Rest & Capacity',
              'Lifestyle & Freedom',
            ].map((category) => (
              <button
                key={category}
                className="w-full text-left p-4 border border-champagne rounded-lg hover:border-wine transition"
              >
                {category}
              </button>
            ))}
          </div>
        </div>
      </div>
    </div>
  );
}
