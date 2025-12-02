'use client';

import { useEffect, useState } from 'react';
import { supabase } from '../../lib/supabaseClient';

/**
 * Muestra un listado de las requisiciones más recientes para el usuario.
 */
export default function Dashboard() {
  const [requisiciones, setRequisiciones] = useState<any[]>([]);

  useEffect(() => {
    const fetchData = async () => {
      const { data, error } = await supabase
        .from('requisiciones')
        .select('*')
        .limit(10)
        .order('fecha_creacion', { ascending: false });
      if (!error) {
        setRequisiciones(data || []);
      }
    };
    fetchData();
  }, []);

  return (
    <div>
      <h1 className="text-2xl font-bold mb-4">Dashboard</h1>
      <div className="overflow-x-auto">
        <table className="min-w-full bg-white shadow">
          <thead>
            <tr>
              <th className="py-2 px-4 border-b">ID</th>
              <th className="py-2 px-4 border-b">Centro</th>
              <th className="py-2 px-4 border-b">Fecha</th>
              <th className="py-2 px-4 border-b">Estado</th>
            </tr>
          </thead>
          <tbody>
            {requisiciones.map((req) => (
              <tr key={req.id}>
                <td className="py-2 px-4 border-b">{req.id}</td>
                <td className="py-2 px-4 border-b">{req.centro_id}</td>
                <td className="py-2 px-4 border-b">
                  {req.fecha_creacion ? new Date(req.fecha_creacion).toLocaleDateString() : ''}
                </td>
                <td className="py-2 px-4 border-b">{req.estado}</td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>
    </div>
  );
}
