# Use OpenJDK 17 as base image (Java 16+ requirement)
FROM openjdk:17-jdk-slim

# Set working directory
WORKDIR /app

# Install necessary packages
RUN apt-get update && apt-get install -y \
    wget \
    netcat-openbsd \
    default-mysql-client \
    && rm -rf /var/lib/apt/lists/*

# Copy all application files
COPY . .

# Create the dist directory and copy lidium.jar to match the launch.bat expectation
RUN mkdir -p dist && cp lib/lidium.jar dist/lidium.jar

# Create logs directory for GC logs and heap dumps
RUN mkdir -p /app/logs

# Set optimized JVM environment variables for MapleStory server performance
ENV JAVA_OPTS="-server \
    -Xms2g -Xmx4g \
    -XX:+UseG1GC \
    -XX:MaxGCPauseMillis=100 \
    -XX:+UseStringDeduplication \
    -XX:+OptimizeStringConcat \
    -XX:+UseCompressedOops \
    -XX:+UseCompressedClassPointers \
    -XX:+UnlockExperimentalVMOptions \
    -XX:+UseCGroupMemoryLimitForHeap \
    -XX:NewRatio=2 \
    -XX:SurvivorRatio=8 \
    -XX:+DisableExplicitGC \
    -XX:+ParallelRefProcEnabled \
    -XX:+UseStringCache \
    -XX:StringTableSize=1000003 \
    -Dnet.sf.odinms.wzpath=wz/ \
    -Djava.awt.headless=true \
    -Dfile.encoding=UTF-8 \
    -Djava.net.preferIPv4Stack=true \
    -Djava.security.egd=file:/dev/./urandom \
    -XX:+HeapDumpOnOutOfMemoryError \
    -XX:HeapDumpPath=/app/logs/ \
    -XX:+PrintGCDetails \
    -XX:+PrintGCTimeStamps \
    -XX:+PrintGCApplicationStoppedTime \
    -Xloggc:/app/logs/gc.log \
    -XX:+UseGCLogFileRotation \
    -XX:NumberOfGCLogFiles=5 \
    -XX:GCLogFileSize=10M"

# Expose the default MapleStory server ports
# 8484 - Login server
# 7575 - Channel server  
# 8585 - World server
EXPOSE 8484 7575 8585

# Create a startup script that mimics launch.bat functionality
RUN echo '#!/bin/bash\n\
    echo "Starting v111 Server Console"\n\
    \n\
    # Use Docker database configuration if available\n\
    if [ -f "db.docker.properties" ]; then\n\
    echo "Using Docker database configuration"\n\
    cp db.docker.properties db.properties\n\
    fi\n\
    \n\
    # Wait for MySQL to be ready\n\
    echo "Waiting for MySQL to be ready..."\n\
    while ! nc -z mysql 3306; do\n\
    echo "MySQL not ready, waiting..."\n\
    sleep 2\n\
    done\n\
    echo "MySQL connection established!"\n\
    \n\
    # Wait for database to be fully initialized with our schema\n\
    echo "Checking if Lidium database is properly initialized..."\n\
    DB_READY=false\n\
    RETRY_COUNT=0\n\
    MAX_RETRIES=30\n\
    \n\
    while [ "$DB_READY" = false ] && [ $RETRY_COUNT -lt $MAX_RETRIES ]; do\n\
    # Check if initialization completion marker exists\n\
    if mysql -h mysql -u root -prootpassword -D Lidium -e "SELECT COUNT(*) FROM init_status WHERE init_complete = 1;" 2>/dev/null | grep -q "1"; then\n\
    echo "Database initialization complete - Lidium database is ready!"\n\
    DB_READY=true\n\
    else\n\
    echo "Database initialization in progress, waiting for SQL import to complete... (attempt $((RETRY_COUNT + 1))/$MAX_RETRIES)"\n\
    sleep 3\n\
    RETRY_COUNT=$((RETRY_COUNT + 1))\n\
    fi\n\
    done\n\
    \n\
    if [ "$DB_READY" = false ]; then\n\
    echo "ERROR: Database initialization timeout. Please check if lidium.sql was imported correctly."\n\
    exit 1\n\
    fi\n\
    \n\
    echo "Starting Lidium server..."\n\
    export CLASSPATH=".:dist/lidium.jar:lib/*"\n\
    java $JAVA_OPTS server.Start\n\
    ' > /app/start.sh && chmod +x /app/start.sh

# Set the default command
CMD ["/app/start.sh"]
