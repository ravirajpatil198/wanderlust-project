# Stage 1
FROM node:21 AS backend-builder

# setup the working dir
WORKDIR /app

# Install locked dependencies before copying application files.
COPY package*.json ./
RUN npm ci
COPY . .

# Stage 2
FROM node:21-slim

# setup the working dir
WORKDIR /app

# copy the above stage as compressed
COPY --from=backend-builder /app .

# Port
EXPOSE 8080

# App
CMD ["npm", "start"]
