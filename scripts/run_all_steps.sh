#!/bin/bash
#############################################
# Pipeline Runner - Execute All Steps
# Runs all pipeline scripts in sequence
#############################################

set -euo pipefail

echo "=========================================="
echo "   E. coli Variant Calling Pipeline"
echo "   Complete Execution"
echo "=========================================="
echo ""
echo "This will run all 6 pipeline steps:"
echo "  1. Quality Control (FastQC)"
echo "  2. Read Alignment (BWA)"
echo "  3. Mark Duplicates (Picard)"
echo "  4. Variant Calling (GATK)"
echo "  5. Variant Annotation (SnpEff)"
echo "  6. Variant Analysis & Statistics"
echo ""
echo "Estimated total time: 35-45 minutes"
echo ""
read -p "Press Enter to start or Ctrl+C to cancel..."

# Run each step
./scripts/02_quality_control.sh || { echo "Step 1 failed!"; exit 1; }
./scripts/03_alignment.sh || { echo "Step 2 failed!"; exit 1; }
./scripts/04_mark_duplicates.sh || { echo "Step 3 failed!"; exit 1; }
./scripts/05_variant_calling.sh || { echo "Step 4 failed!"; exit 1; }
./scripts/06_variant_annotation.sh || { echo "Step 5 failed!"; exit 1; }
./scripts/07_variant_analysis.sh || { echo "Step 6 failed!"; exit 1; }

echo ""
echo "=========================================="
echo "   ALL STEPS COMPLETE!"
echo "=========================================="
echo ""
echo "Check final summary:"
echo "  cat results/06_final/ecoli_sample_FINAL_SUMMARY.txt"
