FROM node:22-alpine AS build
WORKDIR /app/landing

# Build-time public identifier de GlitchTip. Se recibe desde Coolify.
ARG VITE_GLITCHTIP_DSN
ENV VITE_GLITCHTIP_DSN=$VITE_GLITCHTIP_DSN

COPY landing/package*.json ./
RUN npm ci
COPY landing/ .
RUN npm run build

FROM nginxinc/nginx-unprivileged:alpine
USER root
COPY --from=build /app/landing/dist /usr/share/nginx/html
COPY nginx/default.conf /etc/nginx/conf.d/default.conf
RUN chown -R nginx:nginx /usr/share/nginx/html /etc/nginx/conf.d/default.conf \
    && chmod -R a+rX /usr/share/nginx/html \
    && chmod a+r /etc/nginx/conf.d/default.conf
USER nginx
EXPOSE 8080
CMD ["nginx", "-g", "daemon off;"]
