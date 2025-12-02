'use client';

import { useState, useEffect } from 'react';
import { supabase } from '../../lib/supabaseClient';

interface SelectedItem {
  item_id: number | null;
  cantidad: number;
}

/**
 * Página para gestionar requisiciones: crear nuevas y ver el historial.
 */
export default function RequisicionesPage() {
  const [itemsCatalog, setItemsCatalog] = useState<any[]>([]);
  const [selectedItems, setSelectedItems] = useState<SelectedItem[]>([]);
  const [message, setMessage] = useState<string | null>(null);
  const [requisiciones, setRequisiciones] = useState<any[]>([]);

  useEffect(() => {
    const fetchInitialData = async () => {
      const { data: items } = await supabase.from('items').select('id, descripcion');
      setItemsCatalog(items || []);
      const { data: reqs } = await supabase.from('requisiciones').select('*').order('fecha_creacion', { ascending: false });
      setRequisiciones(reqs || []);
    };
    fetchInitialData();
  }, []);

  const addItemRow = () => {
    setSelectedItems([...selectedItems, { item_id: null, cantidad: 1 }]);
  };

  const updateSelectedItem = (index: number, field: keyof SelectedItem, value: any) => {
    const updated = [...selectedItems];
    updated[index] = { ...updated[index], [field]: value };
    setSelectedItems(updated);
  };

  const createRequisicion = async () => {
    const { data: { user } } = await supabase.auth.getUser();
    if (!user) {
      setMessage('Debe iniciar sesión para crear una requisición.');
      return;
    }
    const { data: requisicionData, error } = await supabase
      .from('requisiciones')
      .insert({
        centro_id: 1, // Estático, idealmente proviene del contexto del usuario
        solicitante_id: user.id,
        periodo: new Date().toISOString().slice(0, 7),
        tipo_frecuencia: 'ad-hoc',
        estado: 'ENVIADA',
      })
      .select();
    if (error || !requisicionData) {
      setMessage(error?.message || 'Error al crear requisición');
      return;
    }
    const requisicionId = requisicionData[0].id;
    const itemsToInsert = selectedItems
      .filter(item => item.item_id)
      .map(item => ({
        requisicion_id: requisicionId,
        item_id: item.item_id!,
        cantidad_solicitada: item.cantidad,
        justificacion: '',
      }));
    if (itemsToInsert.length === 0) {
      setMessage('Debe seleccionar al menos un ítem.');
      return;
    }
    const { error: itemsError } = await supabase.from('requisicion_items').insert(itemsToInsert);
    if (itemsError) {
      setMessage(itemsError.message);
    } else {
      setMessage('Requisición creada correctamente.');
      const { data: reqs } = await supabase.from('requisiciones').select('*').order('fecha_creacion', { ascending: false });
      setRequisiciones(reqs || []);
      setSelectedItems([]);
    }
  };

  return (
    <div>
      <h1 className="text-2xl font-bold mb-4">Requisiciones</h1>
      <button
        onClick={addItemRow}
        className="bg-green-600 text-white px-4 py-2 rounded mb-4"
      >
        Agregar ítem
      </button>
      {selectedItems.map((item, index) => (
        <div key={index} className="flex space-x-2 mb-2">
          <select
            value={item.item_id ?? ''}
            onChange={e => updateSelectedItem(index, 'item_id', e.target.value ? parseInt(e.target.value) : null)}
            className="p-2 border rounded w-2/3"
          >
            <option value="">Seleccione un ítem</option>
            {itemsCatalog.map((it: any) => (
              <option key={it.id} value={it.id}>
                {it.descripcion}
              </option>
            ))}
          </select>
          <input
            type="number"
            value={item.cantidad}
            onChange={e => updateSelectedItem(index, 'cantidad', parseInt(e.target.value) || 1)}
            className="p-2 border rounded w-1/3"
            min="1"
          />
        </div>
      ))}
      <button
        onClick={createRequisicion}
        className="bg-blue-600 text-white px-4 py-2 rounded"
      >
        Enviar requisición
      </button>
      {message && <p className="mt-2 text-green-600">{message}</p>}
      <h2 className="text-xl font-semibold mt-8 mb-4">Historial</h2>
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
