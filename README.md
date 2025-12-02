# Metrored Compras

Esta es una aplicación web desarrollada con Next.js y Supabase para automatizar el proceso de compras de Metrored. Incluye módulos de requisiciones, aprobaciones, RFQs, órdenes de compra, recepción de mercancía y manejo de proveedores, siguiendo las buenas prácticas descritas en el procedimiento.

## Instalación

1. Clona este repositorio y entra en la carpeta:

```bash
git clone https://github.com/MetroredEC/metrored-compras.git
cd metrored-compras
```

2. Instala dependencias:

```bash
npm install
```

3. Crea un proyecto en [Supabase](https://supabase.com) y configura las tablas ejecutando el script SQL en `schema/schema.sql`. Puedes usar la sección SQL de Supabase o herramientas como psql.

4. Copia `.env.example` a `.env` y rellena las variables con tus credenciales de Supabase:

```bash
cp .env.example .env
```

Edita `.env` y coloca:

```
NEXT_PUBLIC_SUPABASE_URL=https://...supabase.co
NEXT_PUBLIC_SUPABASE_ANON_KEY=tu-anon-key
```

5. Ejecuta la aplicación en modo desarrollo:

```bash
npm run dev
```

6. Accede a `http://localhost:3000` en tu navegador.

## Estructura del proyecto

- `app/`: contiene las rutas de la aplicación usando el App Router de Next.js.
- `lib/`: incluye el cliente de Supabase.
- `components/`: componentes reutilizables como la barra de navegación.
- `schema/`: script SQL con la definición de las tablas necesarias.
- `tailwind.config.js` y `postcss.config.js`: configuración de Tailwind CSS.

## Licencia

MIT
