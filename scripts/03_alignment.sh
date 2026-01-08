#!/bin/bash
#############################################
# Step 2: Read Alignment with BWA-MEM
# Purpose: Map reads to reference genome
# Input: FASTQ files + Reference genome
# Output: Sorted BAM file with index
#############################################

set -euo pipefail

echo "=========================================="
echo "   Step 2: Read Alignment (BWA-MEM)"
echo "=========================================="
echo ""

# Variables
REF="reference/genome/ecoli_k12.fna"
R1="data/ecoli_R1.fastq.gz"
R2="data/ecoli_R2.fastq.gz"
SAMPLE="ecoli_sample"
OUTPUT_DIR="results/02_aligned"
OUTPUT_BAM="${OUTPUT_DIR}/${SAMPLE}_sorted.bam"

# Read group information (REQUIRED for GATK)
RG="@RG\tID:${SAMPLE}\tSM:${SAMPLE}\tPL:ILLUMINA\tLB:lib1\tPU:unit1"

# Create output directory
mkdir -p ${OUTPUT_DIR}

# Check input files
if [ ! -f "$REF" ]; then
    echo "ERROR: Reference genome not found!"
    exit 1
fi

if [ ! -f "${REF}.bwt" ]; then
    echo "ERROR: BWA index not found! Run indexing first."
    exit 1
fi

echo "Starting alignment..."
echo ""
echo "Configuration:"
echo "  Reference: $REF ($(du -h $REF | cut -f1))"
echo "  Sample: $SAMPLE"
echo "  Threads: 2"
echo "  Read group: $RG"
echo ""
echo ""

# Run BWA-MEM with piped sorting
bwa mem -t 2 -R "$RG" -M $REF $R1 $R2 \
    2> ${OUTPUT_DIR}/${SAMPLE}_bwa.log \
    | samtools view -Sb - \
    | samtools sort -@ 2 -m 1500M -o $OUTPUT_BAM -

echo ""
echo "Alignment complete!"
echo ""

# Index the BAM file
echo "Indexing BAM file..."
samtools index $OUTPUT_BAM

# Generate alignment statistics
echo "Generating statistics..."
samtools flagstat $OUTPUT_BAM > ${OUTPUT_DIR}/${SAMPLE}_flagstat.txt
samtools stats $OUTPUT_BAM > ${OUTPUT_DIR}/${SAMPLE}_stats.txt

echo ""
echo "=========================================="
echo "   Alignment Summary"
echo "=========================================="
echo ""

# Display flagstat results
cat ${OUTPUT_DIR}/${SAMPLE}_flagstat.txt

echo ""
echo "Output files:"
ls -lh ${OUTPUT_DIR}/

echo ""
echo "✓ Step 2 complete!"

