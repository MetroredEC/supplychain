import './globals.css';
import type { ReactNode } from 'react';
import Navigation from '../components/Navigation';

export const metadata = {
  title: 'Metrored Compras',
  description: 'Plataforma de gestión de compras de Metrored',
};

export default function RootLayout({
  children,
}: {
  children: ReactNode;
}) {
  return (
    <html lang="es">
      <body className="min-h-screen">
        <Navigation />
        <main className="p-4 container mx-auto">{children}</main>
      </body>
    </html>
  );
}
