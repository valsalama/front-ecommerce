# ============ ETAPA 1: build (la cocina) ============
# Imagen con Node para instalar dependencias y compilar React con Vite
FROM node:24-alpine AS build
WORKDIR /app

# Primero solo package.json y package-lock.json: si no cambian, se reutilizan las dependencias (caché)
COPY package.json package-lock.json ./
RUN npm ci

# Después el resto del código, y se compila: genera la carpeta dist/
COPY . .
RUN npm run build

# ============ ETAPA 2: runtime (el plato) ============
# Imagen limpia con solo Nginx, sin Node ni node_modules
FROM nginx:alpine

# Mi configuración de Nginx reemplaza la que trae por defecto
COPY nginx.conf /etc/nginx/conf.d/default.conf

# Traigo SOLO el build de React a la carpeta que sirve Nginx (el "root" del nginx.conf)
COPY --from=build /app/dist /usr/share/nginx/html

# Nginx escucha en el 80
EXPOSE 80