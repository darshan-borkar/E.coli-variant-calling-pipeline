#!/bin/bash
#############################################
# Data Verification Script
# Verifies all downloaded data and indices
# Author: Darshan Borkar
# Date: November 12, 2025
#############################################

echo "=========================================="
echo "   Complete Data Verification"
echo "=========================================="
echo ""

SUCCESS=0
TOTAL=0

check_file() {
    TOTAL=$((TOTAL + 1))
    FILE=$1
    DESCRIPTION=$2
    
    echo -n "[$TOTAL] Checking $DESCRIPTION... "
    
    if [ -f "$FILE" ]; then
        SIZE=$(du -h "$FILE" | cut -f1)
        echo "✓ ($SIZE)"
        SUCCESS=$((SUCCESS + 1))
    else
        echo "✗ Missing"
    fi
}

# ===== REFERENCE GENOME =====
echo "Reference Genome Files:"
check_file "reference/genome/ecoli_k12.fna" "E. coli K-12 MG1655 FASTA"
echo ""

echo "BWA Indices:"
check_file "reference/genome/ecoli_k12.fna.amb" "BWA .amb index"
check_file "reference/genome/ecoli_k12.fna.ann" "BWA .ann index"
check_file "reference/genome/ecoli_k12.fna.bwt" "BWA .bwt index"
check_file "reference/genome/ecoli_k12.fna.pac" "BWA .pac index"
check_file "reference/genome/ecoli_k12.fna.sa" "BWA .sa index"
echo ""

echo "Other Reference Indices:"
check_file "reference/genome/ecoli_k12.fna.fai" "SAMtools faidx"
check_file "reference/genome/ecoli_k12.dict" "GATK sequence dictionary"
echo ""

# ===== SEQUENCING DATA =====
echo "Sequencing Data:"
check_file "data/ecoli_R1.fastq.gz" "Forward reads (R1)"
check_file "data/ecoli_R2.fastq.gz" "Reverse reads (R2)"
echo ""

# ===== FILE INTEGRITY =====
echo "File Integrity Tests:"
echo -n "[$((TOTAL + 1))] R1 gzip integrity... "
TOTAL=$((TOTAL + 1))
if gzip -t data/ecoli_R1.fastq.gz 2>/dev/null; then
    echo "✓ Valid"
    SUCCESS=$((SUCCESS + 1))
else
    echo "✗ Corrupted"
fi

echo -n "[$((TOTAL + 1))] R2 gzip integrity... "
TOTAL=$((TOTAL + 1))
if gzip -t data/ecoli_R2.fastq.gz 2>/dev/null; then
    echo "✓ Valid"
    SUCCESS=$((SUCCESS + 1))
else
    echo "✗ Corrupted"
fi
echo ""

# ===== READ COUNTS =====
echo "Read Count Analysis:"
echo -n "Counting reads in R1... "
R1_READS=$(zcat data/ecoli_R1.fastq.gz | wc -l | awk '{print $1/4}')
echo "${R1_READS} reads"

echo -n "Counting reads in R2... "
R2_READS=$(zcat data/ecoli_R2.fastq.gz | wc -l | awk '{print $1/4}')
echo "${R2_READS} reads"

echo -n "[$((TOTAL + 1))] Read count matching... "
TOTAL=$((TOTAL + 1))
if [ "$R1_READS" = "$R2_READS" ]; then
    echo "✓ Matched (${R1_READS} pairs)"
    SUCCESS=$((SUCCESS + 1))
else
    echo "✗ Mismatched (R1: ${R1_READS}, R2: ${R2_READS})"
fi
echo ""

# ===== SNPEFF DATABASE =====
echo "Annotation Database:"
echo -n "[$((TOTAL + 1))] SnpEff E. coli K-12 MG1655 database... "
TOTAL=$((TOTAL + 1))
if [ -d "tools/snpEff/data/Escherichia_coli_str_k_12_substr_mg1655" ]; then
    DB_SIZE=$(du -sh tools/snpEff/data/Escherichia_coli_str_k_12_substr_mg1655 | cut -f1)
    echo "✓ Present (${DB_SIZE})"
    SUCCESS=$((SUCCESS + 1))
else
    echo "⚠ Not installed (annotation will be skipped)"
fi
echo ""

# ===== SUMMARY =====
echo "=========================================="
echo "   Verification Summary"
echo "=========================================="
echo ""
echo "Files/Checks verified: $SUCCESS/$TOTAL"
echo ""

# Calculate percentages
PERCENT=$((SUCCESS * 100 / TOTAL))

if [ $SUCCESS -eq $TOTAL ]; then
    echo "✓ ALL CHECKS PASSED! (100%)"
    echo ""
    echo "Status: Ready for pipeline execution"
    exit 0
elif [ $PERCENT -ge 90 ]; then
    echo "✓ MOSTLY COMPLETE ($PERCENT%)"
    echo ""
    echo "Status: Core files present, can proceed"
    exit 0
else
    echo "✗ INCOMPLETE ($PERCENT%)"
    echo ""
    echo "Status: Missing critical files"
    exit 1
fi

