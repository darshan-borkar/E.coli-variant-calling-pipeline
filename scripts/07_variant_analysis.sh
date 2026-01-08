#!/bin/bash
set -euo pipefail

echo "=========================================="
echo "   Step 6: Variant Analysis"
echo "=========================================="
echo ""

REF="reference/genome/ecoli_k12.fna"
SAMPLE="ecoli_sample"
RAW_VCF="results/04_variants/${SAMPLE}_raw_variants.vcf.gz"
ANNOTATED_VCF="results/05_annotation/${SAMPLE}_annotated.vcf.gz"
OUTPUT_DIR="results/06_final"

mkdir -p ${OUTPUT_DIR}

echo "[$(date)] Starting variant analysis..."
echo ""

# Extract SNPs
echo "Step 1: Extracting SNPs..."
gatk SelectVariants \
    -R $REF \
    -V $RAW_VCF \
    -O ${OUTPUT_DIR}/${SAMPLE}_snps.vcf.gz \
    --select-type-to-include SNP

# Extract INDELs
echo "Step 2: Extracting INDELs..."
gatk SelectVariants \
    -R $REF \
    -V $RAW_VCF \
    -O ${OUTPUT_DIR}/${SAMPLE}_indels.vcf.gz \
    --select-type-to-include INDEL

# Generate statistics
echo "Step 3: Generating statistics..."
bcftools stats $RAW_VCF > ${OUTPUT_DIR}/${SAMPLE}_stats.txt

# Count variants
TOTAL=$(bcftools view -H $RAW_VCF | wc -l)
SNPS=$(bcftools view -H ${OUTPUT_DIR}/${SAMPLE}_snps.vcf.gz | wc -l)
INDELS=$(bcftools view -H ${OUTPUT_DIR}/${SAMPLE}_indels.vcf.gz | wc -l)

# Annotation impact
if [ -f "$ANNOTATED_VCF" ]; then
    echo "Step 4: Analyzing annotation impact..."
    HIGH=$(zcat $ANNOTATED_VCF | grep -v "^#" | grep -c "HIGH" || echo 0)
    MOD=$(zcat $ANNOTATED_VCF | grep -v "^#" | grep -c "MODERATE" || echo 0)
    LOW=$(zcat $ANNOTATED_VCF | grep -v "^#" | grep -c "LOW" || echo 0)
    MODIFIER=$(zcat $ANNOTATED_VCF | grep -v "^#" | grep -c "MODIFIER" || echo 0)
else
    HIGH=0
    MOD=0
    LOW=0
    MODIFIER=0
fi

# Create summary
SUMMARY="${OUTPUT_DIR}/${SAMPLE}_FINAL_SUMMARY.txt"

cat > $SUMMARY << REPORT
========================================
E. coli Variant Calling Pipeline
Final Analysis Summary
========================================

Sample: $SAMPLE
Analysis Date: $(date)
Pipeline: FastQC → BWA → MarkDuplicates → GATK → SnpEff

----------------------------------------
Variant Counts
----------------------------------------
Total variants: $TOTAL
  - SNPs: $SNPS ($(echo "scale=1; $SNPS*100/$TOTAL" | bc)%)
  - INDELs: $INDELS ($(echo "scale=1; $INDELS*100/$TOTAL" | bc)%)

SNP/INDEL ratio: $(echo "scale=1; $SNPS/$INDELS" | bc):1

----------------------------------------
Functional Annotation (Impact)
----------------------------------------
HIGH impact:     $HIGH
MODERATE impact: $MOD
LOW impact:      $LOW
MODIFIER:        $MODIFIER

----------------------------------------
Output Files
----------------------------------------
Raw variants:    ${RAW_VCF}
SNPs only:       ${OUTPUT_DIR}/${SAMPLE}_snps.vcf.gz
INDELs only:     ${OUTPUT_DIR}/${SAMPLE}_indels.vcf.gz
Annotated:       ${ANNOTATED_VCF}
Statistics:      ${OUTPUT_DIR}/${SAMPLE}_stats.txt

========================================
Pipeline Complete!
========================================
REPORT

echo ""
echo "[$(date)] Analysis complete!"
echo ""
cat $SUMMARY

echo ""
echo "Summary saved to: $SUMMARY"
echo ""
echo "✓ COMPLETE PIPELINE FINISHED!"
