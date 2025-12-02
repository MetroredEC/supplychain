'use client';

import Link from 'next/link';

/**
 * Barra de navegación principal. Incluye enlaces a las rutas básicas.
 */
export default function Navigation() {
  return (
    <nav className="bg-white shadow mb-4">
      <div className="container mx-auto flex items-center justify-between p-4">
        <div className="text-xl font-bold">
          Metrored Compras
        </div>
        <div className="space-x-4">
          <Link href="/login" className="text-blue-600 hover:underline">Login</Link>
          <Link href="/dashboard" className="text-blue-600 hover:underline">Dashboard</Link>
          <Link href="/requisiciones" className="text-blue-600 hover:underline">Requisiciones</Link>
        </div>
      </div>
    </nav>
  );
}
