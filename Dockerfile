FROM intersystemsdc/iris-community:latest

WORKDIR /home/irisowner/dev

USER root
COPY --chown=irisowner:irisowner src/ src/
COPY --chown=irisowner:irisowner iris.script iris.script
USER irisowner

RUN iris start IRIS \
    && iris session IRIS < iris.script \
    && iris stop IRIS quietly
