# Base OS
FROM ubuntu:22.04

# Prevent interactive prompts
ENV DEBIAN_FRONTEND=noninteractive

# Install OS-level dependencies
RUN apt-get update && apt-get install -y \
    openjdk-11-jre-headless \
    bwa \
    samtools \
    bcftools \
    fastqc \
    wget \
    curl \
    unzip \
    git \
    locales \
    && apt-get clean

# Set locale (to avoid LC_ALL warnings)
RUN locale-gen en_US.UTF-8
ENV LANG en_US.UTF-8  
ENV LANGUAGE en_US:en  
ENV LC_ALL en_US.UTF-8  

# Install GATK
RUN wget https://github.com/broadinstitute/gatk/releases/download/4.5.0.0/gatk-4.5.0.0.zip \
    && unzip gatk-4.5.0.0.zip \
    && mv gatk-4.5.0.0 /opt/gatk \
    && chmod +x /opt/gatk/gatk \
    && rm gatk-4.5.0.0.zip

ENV PATH="/opt/gatk:${PATH}"

# Install SnpEff (and download the E. coli DB)
RUN wget https://sourceforge.net/projects/snpeff/files/snpEff_latest_core.zip/download -O snpEff_latest_core.zip \
    && unzip snpEff_latest_core.zip -d /opt/ \
    && rm snpEff_latest_core.zip \
    && java -jar /opt/snpEff/snpEff.jar download Escherichia_coli_str_k_12_substr_mg1655

ENV PATH="/opt/snpEff:${PATH}"

# Set working directory
WORKDIR /workspace

# Copy scripts and docs (pipeline logic) into the image
COPY scripts/ /workspace/scripts/
COPY docs/ /workspace/docs/

# On startup, just drop user into bash (pipeline runs interactively)
ENTRYPOINT ["/bin/bash"]
