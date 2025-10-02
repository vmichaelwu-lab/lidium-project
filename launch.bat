@echo off
@title v111 Server Console - Optimized
set CLASSPATH=.;dist\lidium.jar;lib\*

REM Create logs directory if it doesn't exist
if not exist "logs" mkdir logs

REM Optimized JVM settings for MapleStory server performance
java -server ^
    -Xms2g -Xmx4g ^
    -XX:+UseG1GC ^
    -XX:MaxGCPauseMillis=100 ^
    -XX:+UseStringDeduplication ^
    -XX:+OptimizeStringConcat ^
    -XX:+UseCompressedOops ^
    -XX:+UseCompressedClassPointers ^
    -XX:NewRatio=2 ^
    -XX:SurvivorRatio=8 ^
    -XX:+DisableExplicitGC ^
    -XX:+ParallelRefProcEnabled ^
    -XX:+UseStringCache ^
    -XX:StringTableSize=1000003 ^
    -Dnet.sf.odinms.wzpath=wz\ ^
    -Djava.awt.headless=true ^
    -Dfile.encoding=UTF-8 ^
    -Djava.net.preferIPv4Stack=true ^
    -Djava.security.egd=file:/dev/./urandom ^
    -XX:+HeapDumpOnOutOfMemoryError ^
    -XX:HeapDumpPath=logs\ ^
    -XX:+PrintGCDetails ^
    -XX:+PrintGCTimeStamps ^
    -XX:+PrintGCApplicationStoppedTime ^
    -Xloggc:logs\gc.log ^
    -XX:+UseGCLogFileRotation ^
    -XX:NumberOfGCLogFiles=5 ^
    -XX:GCLogFileSize=10M ^
    server.Start
pause