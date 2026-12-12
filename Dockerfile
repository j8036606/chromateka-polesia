FROM node:22-alpine
ENV NODE_ENV=production PORT=3000
WORKDIR /app
RUN addgroup -S app && adduser -S app -G app
COPY --chown=app:app package.json build.mjs server.mjs ./
COPY --chown=app:app src ./src
COPY --chown=app:app tools ./tools
COPY --chown=app:app api ./api
COPY --chown=app:app public ./public
RUN node build.mjs && node tools/postbuild.mjs && node tools/check.mjs
USER app
EXPOSE 3000
HEALTHCHECK --interval=30s --timeout=4s --start-period=5s CMD node -e "fetch('http://127.0.0.1:3000/api/machines').then(r=>process.exit(r.ok?0:1)).catch(()=>process.exit(1))"
CMD ["node","server.mjs"]
