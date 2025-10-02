@echo off
@title v111 Server Console
set CLASSPATH=.;dist\lidium.jar;lib\*
java -server -Dnet.sf.odinms.wzpath=wz\ server.Start
pause