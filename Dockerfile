FROM amazoncorretto:25-alpine3.22-jdk

ENV LANG=en_US.UTF-8 \
  JVM_MEM_ARGS="-Xms16m -Xmx64m" \
  JVM_ARGS="" \
  TZ="America/New_York" \
  PATH=/opt/veupathdb/bin:$PATH

RUN apk add --no-cache \
     wget git tzdata unzip make gcc netcat-openbsd musl-dev \
     curl libcurl curl-dev  \
     perl perl-dbi perl-test-nowarnings perl-dbd-pg \
     python3 python3-dev py3-pip py3-numpy \
  && cp /usr/share/zoneinfo/America/New_York /etc/localtime \
  && echo ${TZ} > /etc/timezone \
  && pip install --break-system-packages pybigwig

# DBI UTILS
ARG LIB_DBI_UTILS_VERSION=1.1.1
RUN mkdir -p /opt/veupathdb/lib/perl \
  && cd /opt/veupathdb/lib/perl \
  && wget -q https://github.com/VEuPathDB/lib-perl-dbi-utils/releases/download/v${LIB_DBI_UTILS_VERSION}/dbi-utils-v${LIB_DBI_UTILS_VERSION}.zip -O utils.zip \
  && unzip utils.zip \
  && rm utils.zip

ARG VDI_LIB_RNASEQ_GIT_COMMIT_SHA=272678cb4e51099d51ec37f7e384689e6f94c5cc
RUN git clone https://github.com/VEuPathDB/vdi-lib-plugin-rnaseq.git \
  && cd vdi-lib-plugin-rnaseq \
  && git checkout ${VDI_LIB_RNASEQ_GIT_COMMIT_SHA} \
  && mkdir -p /opt/veupathdb/lib/perl /opt/veupathdb/bin \
  && cp lib/perl/BigWigUtils.pm /opt/veupathdb/lib/perl \
  && cp bin/* /opt/veupathdb/bin \
  && rm -rf vdi-lib-plugin-rnaseq

ARG VDI_LIB_PERL_GIT_COMMIT_SHA=609cb995fa95a936c90e44ff3db04a71c61a4fc5
RUN git clone https://github.com/VEuPathDB/vdi-lib-perl-utils.git \
  && cd vdi-lib-perl-utils \
  && git checkout ${VDI_LIB_PERL_GIT_COMMIT_SHA} \
  && mkdir -p /opt/veupathdb/lib/perl /opt/veupathdb/bin \
  && cp lib/perl/*.pm /opt/veupathdb/lib/perl \
  && rm -rf vdi-lib-perl-utils

RUN perl -MCPAN -e 'install qq(JSON)'

COPY bin/ /opt/veupathdb/bin
COPY lib/ /opt/veupathdb/lib

RUN chmod +x /opt/veupathdb/bin/*

# VDI PLUGIN SERVER
ARG PLUGIN_SERVER_VERSION=v1.10.1
RUN curl "https://github.com/VEuPathDB/vdi-service/releases/download/${PLUGIN_SERVER_VERSION}/plugin-server.tar.gz" -Lf --no-progress-meter | tar -xz

CMD PLUGIN_ID=rnaseq /startup.sh
