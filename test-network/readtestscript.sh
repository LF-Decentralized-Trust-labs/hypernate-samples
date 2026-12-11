#!/bin/bash

TEST_NAME="${1:-default}"
START="${2:-1}"
END="${3:-100}"
OUTPUT_FILE="read_${TEST_NAME}.csv"

token=$(xh :8801/user/enroll id=admin secret=adminpw | jq -r .token)

echo "iteration,asset_id,read_time_ms" > "$OUTPUT_FILE"
echo "Read mérés indítása ($TEST_NAME | asset_${START}..asset_${END})..."

for i in $(seq "$START" "$END"); do
    ASSET_ID="asset_${i}"
    ARGS="[\"${ASSET_ID}\"]"

    START_TIME=$(date +%s%3N)

    RESPONSE=$(xh --check-status -A bearer -a "$token" :8801/query/channel1/asset-transfer-basic \
        method=ReadAsset args:="$ARGS" 2>&1)
    STATUS=$?

    END_TIME=$(date +%s%3N)
    ELAPSED_MS=$((END_TIME - START_TIME))

    if [ $STATUS -ne 0 ]; then
        echo "HIBA ($ASSET_ID): $RESPONSE"
        exit 1
    fi

    echo "$i,$ASSET_ID,$ELAPSED_MS" >> "$OUTPUT_FILE"
    echo "Read #$i ($ASSET_ID) | ${ELAPSED_MS} ms"
done

echo "Kész! Mentve ide: $OUTPUT_FILE"