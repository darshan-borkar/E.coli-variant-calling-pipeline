#!/bin/bash
#############################################
# Step 1: Quality Control with FastQC
# Purpose: Assess sequencing quality
#############################################

set -euo pipefail

echo "=========================================="
echo "   Step 1: Quality Control (FastQC)"
echo "=========================================="
echo ""

# Variables
R1="data/ecoli_R1.fastq.gz"
R2="data/ecoli_R2.fastq.gz"
OUTPUT_DIR="results/01_fastqc"

# Create output directory
mkdir -p ${OUTPUT_DIR}

# Check input files
if [ ! -f "$R1" ] || [ ! -f "$R2" ]; then
    echo "ERROR: Input files not found!"
    exit 1
fi

echo "[$(date)] Starting FastQC analysis..."
echo ""
echo "Input files:"
echo "  R1: $R1 ($(du -h $R1 | cut -f1))"
echo "  R2: $R2 ($(du -h $R2 | cut -f1))"
echo ""
echo "Output directory: $OUTPUT_DIR"
echo ""
echo "This will take 3-5 minutes..."
echo ""

# Run FastQC
fastqc $R1 $R2 -o $OUTPUT_DIR -t 2 -q

echo ""
echo "[$(date)] FastQC analysis complete!"
echo ""

# List output files
echo "Output files generated:"
ls -lh $OUTPUT_DIR/

echo ""
echo "=========================================="
echo "   Quality Control Summary"
echo "=========================================="
echo ""
echo "HTML reports:"
echo "  - ${OUTPUT_DIR}/ecoli_R1_fastqc.html"
echo "  - ${OUTPUT_DIR}/ecoli_R2_fastqc.html"
echo ""
echo "To view reports:"
echo "  firefox ${OUTPUT_DIR}/ecoli_R1_fastqc.html &"
echo ""
echo "✓ Step 1 complete!"

