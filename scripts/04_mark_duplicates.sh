#!/bin/bash
#############################################
# Step 3: Mark Duplicates with Picard
# Purpose: Identify and mark PCR duplicates
# Input: Sorted BAM file
# Output: Deduplicated BAM file
#############################################

set -euo pipefail

echo "=========================================="
echo "   Step 3: Mark Duplicates (Picard)"
echo "=========================================="
echo ""

# Variables
SAMPLE="ecoli_sample"
INPUT_BAM="results/02_aligned/${SAMPLE}_sorted.bam"
OUTPUT_DIR="results/03_dedup"
OUTPUT_BAM="${OUTPUT_DIR}/${SAMPLE}_dedup.bam"
METRICS="${OUTPUT_DIR}/${SAMPLE}_dup_metrics.txt"

# Create output directory
mkdir -p ${OUTPUT_DIR}

# Check input file
if [ ! -f "$INPUT_BAM" ]; then
    echo "ERROR: Input BAM not found!"
    echo "Please run 03_alignment.sh first."
    exit 1
fi

echo "[$(date)] Starting duplicate marking..."
echo ""
echo "Input: $INPUT_BAM ($(du -h $INPUT_BAM | cut -f1))"
echo "Output: $OUTPUT_BAM"
echo ""
echo "Estimated time: 5-8 minutes"
echo ""

# Run MarkDuplicates
gatk MarkDuplicates \
    -I $INPUT_BAM \
    -O $OUTPUT_BAM \
    -M $METRICS \
    --CREATE_INDEX true \
    --VALIDATION_STRINGENCY LENIENT

echo ""
echo "[$(date)] Duplicate marking complete!"
echo ""

echo "=========================================="
echo "   Duplication Metrics"
echo "=========================================="
echo ""

# Display key metrics
echo "Summary:"
grep "^LIBRARY" -A 1 $METRICS | tail -1 | \
    awk '{print "Total reads: " $3 "\nDuplicates: " $7 " (" $9*100 "%)"}'

echo ""
echo "Detailed metrics saved to:"
echo "  $METRICS"

echo ""
echo "Output files:"
ls -lh ${OUTPUT_DIR}/

echo ""
echo "✓ Step 3 complete!"
