FROM node:18-alpine AS build
WORKDIR /app

COPY package*.json ./
RUN npm ci

COPY . .

# argument BUILD_MODE passed from docker-compose
# fallback to 'production' if not provided
ARG BUILD_MODE=production

RUN npx vue-cli-service build --mode $BUILD_MODE

FROM nginx:alpine AS runtime
COPY --from=build /app/dist /usr/share/nginx/html
COPY nginx.conf /etc/nginx/conf.d/default.conf

EXPOSE 80
CMD ["nginx", "-g", "daemon off;"]