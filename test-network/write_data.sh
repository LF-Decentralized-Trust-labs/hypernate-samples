#!/bin/bash

TEST_NAME="${1:-default}"
OUTPUT_FILE="write_${TEST_NAME}.csv"

PEER_CONTAINER="peer0.org1.example.com"
LEDGER_PATH="/var/hyperledger/production/ledgersData"
COUNT=200

token=$(xh :8801/user/enroll id=admin secret=adminpw | jq -r .token)

echo "iteration,asset_id,tx_time_ms,storage_before_bytes,storage_after_bytes,storage_diff_bytes" > "$OUTPUT_FILE"
echo "200 write tranzakció indítása ($TEST_NAME)..."

for i in $(seq 101 $COUNT); do
    ASSET_ID="asset_${i}"
    ARGS="[\"${ASSET_ID}\",\"black\",\"8\",\"Kis Pista\",\"1500\",\"150\"]"

    SIZE_BEFORE=$(docker exec "$PEER_CONTAINER" du -sb "$LEDGER_PATH" | awk '{print $1}')
    START_TIME=$(date +%s%3N)

    xh -A bearer -a "$token" :8801/invoke/channel1/asset-transfer-basic \
        method=CreateAsset args:="$ARGS" > /dev/null 2>&1

    END_TIME=$(date +%s%3N)
    ELAPSED_MS=$((END_TIME - START_TIME))

    SIZE_AFTER=$(docker exec "$PEER_CONTAINER" du -sb "$LEDGER_PATH" | awk '{print $1}')
    SIZE_DIFF=$((SIZE_AFTER - SIZE_BEFORE))

    echo "$i,$ASSET_ID,$ELAPSED_MS,$SIZE_BEFORE,$SIZE_AFTER,$SIZE_DIFF" >> "$OUTPUT_FILE"
    echo "Write #$i ($ASSET_ID) | ${ELAPSED_MS} ms | +${SIZE_DIFF} B"
done

echo "Kész! Mentve ide: $OUTPUT_FILE"