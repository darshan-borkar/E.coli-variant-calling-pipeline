#!/bin/bash
set -euo pipefail

echo "=========================================="
echo "   Step 5: Variant Annotation (SnpEff)"
echo "=========================================="
echo ""

SAMPLE="ecoli_sample"
INPUT_VCF="results/04_variants/${SAMPLE}_raw_variants.vcf.gz"
OUTPUT_DIR="results/05_annotation"
OUTPUT_VCF="${OUTPUT_DIR}/${SAMPLE}_annotated.vcf"
SUMMARY_HTML="${OUTPUT_DIR}/${SAMPLE}_annotation_summary.html"
DATABASE="Escherichia_coli_str_k_12_substr_mg1655"

mkdir -p ${OUTPUT_DIR}

if [ ! -f "tools/snpEff/snpEff.jar" ]; then
    echo "ERROR: SnpEff not installed!"
    exit 1
fi

if [ ! -f "$INPUT_VCF" ]; then
    echo "ERROR: Input VCF not found!"
    exit 1
fi

echo "[$(date)] Starting variant annotation..."
echo ""

# Run SnpEff
java -Xmx4g -jar tools/snpEff/snpEff.jar \
    $DATABASE \
    $INPUT_VCF \
    -stats $SUMMARY_HTML \
    > $OUTPUT_VCF

echo ""
echo "Compressing and indexing..."
bgzip -f $OUTPUT_VCF
tabix -p vcf ${OUTPUT_VCF}.gz

echo ""
echo "[$(date)] Annotation complete!"
echo ""

# Extract high-impact variants
echo "Extracting high-impact variants..."
zcat ${OUTPUT_VCF}.gz | grep -E "(^#|HIGH)" > ${OUTPUT_DIR}/${SAMPLE}_high_impact.vcf || \
    touch ${OUTPUT_DIR}/${SAMPLE}_high_impact.vcf

if [ -s "${OUTPUT_DIR}/${SAMPLE}_high_impact.vcf" ]; then
    bgzip -f ${OUTPUT_DIR}/${SAMPLE}_high_impact.vcf
    HIGH_COUNT=$(zcat ${OUTPUT_DIR}/${SAMPLE}_high_impact.vcf.gz | grep -v "^#" | wc -l || echo "0")
else
    bgzip -f ${OUTPUT_DIR}/${SAMPLE}_high_impact.vcf
    HIGH_COUNT=0
fi

# Count impact levels
HIGH=$(zcat ${OUTPUT_VCF}.gz | grep -v "^#" | grep -c "HIGH" || echo "0")
MOD=$(zcat ${OUTPUT_VCF}.gz | grep -v "^#" | grep -c "MODERATE" || echo "0")
LOW=$(zcat ${OUTPUT_VCF}.gz | grep -v "^#" | grep -c "LOW" || echo "0")

echo ""
echo "=========================================="
echo "   Annotation Summary"
echo "=========================================="
echo ""
echo "High-impact variants: $HIGH"
echo "Moderate-impact variants: $MOD"
echo "Low-impact variants: $LOW"
echo ""
echo "HTML report: $SUMMARY_HTML"
echo ""
echo "✓ Step 5 complete!"
echo "✓ Next: Run script 07_variant_analysis.sh"
