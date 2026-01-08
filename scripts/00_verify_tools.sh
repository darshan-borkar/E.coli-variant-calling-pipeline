#!/bin/bash
echo "=========================================="
echo "   Tool Verification Script"
echo "=========================================="
echo ""

SUCCESS=0
TOTAL=0

check_tool() {
    TOTAL=$((TOTAL + 1))
    TOOL=$1
    
    echo -n "[$TOTAL] Checking $TOOL... "
    
    if command -v $TOOL &> /dev/null; then
        VERSION=$($TOOL --version 2>&1 | head -1)
        echo "✓ $VERSION"
        SUCCESS=$((SUCCESS + 1))
    else
        echo "✗ Not found"
    fi
}

check_tool java
check_tool fastqc
check_tool bwa
check_tool samtools
check_tool bcftools
check_tool tabix
check_tool gatk

echo ""
echo -n "SnpEff... "
if [ -f "tools/snpEff/snpEff.jar" ]; then
    echo "✓ Installed"
    SUCCESS=$((SUCCESS + 1))
    TOTAL=$((TOTAL + 1))
else
    echo "✗ Not found"
    TOTAL=$((TOTAL + 1))
fi

echo ""
echo "=========================================="
echo "Tools verified: $SUCCESS/$TOTAL"
echo "=========================================="

if [ $SUCCESS -eq $TOTAL ]; then
    echo "✓ All tools ready!"
    exit 0
else
    echo "✗ Some tools missing"
    exit 1
fi
