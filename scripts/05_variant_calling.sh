#!/bin/bash
#############################################
# Step 4: Variant Calling with GATK HaplotypeCaller
# Purpose: Call SNPs and INDELs
# Input: Deduplicated BAM file + Reference
# Output: VCF file with variants
#############################################

set -euo pipefail

echo "=========================================="
echo "   Step 4: Variant Calling (GATK)"
echo "=========================================="
echo ""

# Variables
REF="reference/genome/ecoli_k12.fna"
SAMPLE="ecoli_sample"
INPUT_BAM="results/03_dedup/${SAMPLE}_dedup.bam"
OUTPUT_DIR="results/04_variants"
OUTPUT_VCF="${OUTPUT_DIR}/${SAMPLE}_raw_variants.vcf.gz"

# Create output directory
mkdir -p ${OUTPUT_DIR}

# Check input files
if [ ! -f "$INPUT_BAM" ]; then
    echo "ERROR: Input BAM not found!"
    echo "Please run 04_mark_duplicates.sh first."
    exit 1
fi

echo "[$(date)] Starting variant calling..."
echo ""
echo "Configuration:"
echo "  Reference: $REF"
echo "  Input BAM: $INPUT_BAM ($(du -h $INPUT_BAM | cut -f1))"
echo "  Sample: $SAMPLE"
echo ""
echo "Estimated time: 10-15 minutes"
echo "Memory usage: ~3-4 GB"
echo ""

# Run GATK HaplotypeCaller
gatk HaplotypeCaller \
    -R $REF \
    -I $INPUT_BAM \
    -O $OUTPUT_VCF \
    --native-pair-hmm-threads 2 \
    --java-options "-Xmx3G"

echo ""
echo "[$(date)] Variant calling complete!"
echo ""

# Count variants
TOTAL_VARIANTS=$(bcftools view -H $OUTPUT_VCF | wc -l)

echo "=========================================="
echo "   Variant Calling Results"
echo "=========================================="
echo ""
echo "Total variants called: $TOTAL_VARIANTS"
echo ""
echo "Output file: $OUTPUT_VCF ($(du -h $OUTPUT_VCF | cut -f1))"

echo ""
echo "Output files:"
ls -lh ${OUTPUT_DIR}/

echo ""
echo "✓ Step 4 complete!"
echo "✓ Next: Run script 06_variant_annotation.sh"
