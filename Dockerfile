# ==============================================================================
# Stage 1: Compile Java sources & package ROOT.war (Tomcat 9 / Servlet 3.1 / JDK 17)
# ==============================================================================
FROM tomcat:9.0-jdk17-temurin AS builder
WORKDIR /build

COPY src ./src

RUN mkdir -p /build/webapp/WEB-INF/classes \
    && cp -a src/main/webapp/. /build/webapp/ \
    && find src/main/java -name "*.java" > /build/sources.txt \
    && javac -encoding UTF-8 --release 17 \
       -cp "/usr/local/tomcat/lib/*:/build/webapp/WEB-INF/lib/*" \
       -d /build/webapp/WEB-INF/classes \
       @/build/sources.txt \
    && jar -cf /build/ROOT.war -C /build/webapp .

# ==============================================================================
# Stage 2: Production Tomcat 9.0 Runtime (Hardened & Non-Root)
# ==============================================================================
FROM tomcat:9.0-jdk17-temurin

# Remove default Tomcat webapps (docs, examples, manager) to reduce attack surface
RUN rm -rf /usr/local/tomcat/webapps/*

# Create non-root user for running Tomcat
RUN groupadd -r tomcat && useradd -r -g tomcat -d /usr/local/tomcat -s /sbin/nologin tomcat \
    && chown -R tomcat:tomcat /usr/local/tomcat

COPY --from=builder --chown=tomcat:tomcat /build/ROOT.war /usr/local/tomcat/webapps/ROOT.war

USER tomcat
EXPOSE 8080

# JVM tuning for containerized environments
ENV CATALINA_OPTS="-XX:+UseContainerSupport -XX:MaxRAMPercentage=75.0 -Dfile.encoding=UTF-8"

HEALTHCHECK --interval=20s --timeout=5s --start-period=30s --retries=3 \
  CMD curl -fsS http://localhost:8080/health || exit 1

CMD ["catalina.sh", "run"]
