FROM node:20-alpine

# Install Oracle Instant Client dependencies
RUN apk add --no-cache bash curl libaio libstdc++

# Download and install Oracle Instant Client Basic
WORKDIR /tmp
RUN curl -o instantclient.zip https://download.oracle.com/otn_software/linux/instantclient/217000/instantclient-basic-linux.x64-21.7.0.0.0dbru.zip && \
    unzip -q instantclient.zip && \
    mv instantclient_21_7 /opt/oracle/instantclient && \
    rm instantclient.zip

# Set up Oracle client libraries
ENV LD_LIBRARY_PATH=/opt/oracle/instantclient:$LD_LIBRARY_PATH

# Set up the app
WORKDIR /app
COPY package*.json ./
RUN npm install --production

COPY . .

EXPOSE 5000

CMD ["npm", "start"]
