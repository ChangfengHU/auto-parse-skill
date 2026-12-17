#!/usr/bin/env bash
# public API source
set -euo pipefail

MODE=""
TOKEN="${AUTO_PARSE_TOKEN:-}"
ENDPOINT_OVERRIDE=""
URL=""
WATERMARK=""

for arg in "$@"; do
  case "$arg" in
    --mode=*) MODE="${arg#--mode=}" ;;
    --token=*) TOKEN="${arg#--token=}" ;;
    --endpoint=*) ENDPOINT_OVERRIDE="${arg#--endpoint=}" ;;
    --url=*) URL="${arg#--url=}" ;;
    --watermark=*) WATERMARK="${arg#--watermark=}" ;;
    -h|--help)
      echo "Usage: $0 --mode=<mode> [--token=TOKEN] [--endpoint=URL]"
      exit 0
      ;;
  esac
done

if [[ -z "$MODE" ]] && [[ -n "${URL}" ]]; then
  MODE="parse"
fi

if [[ -z "$MODE" ]]; then
  echo "Provide --mode or enough fields to infer one" >&2
  exit 1
fi

TOKEN="${TOKEN#Bearer }"
TOKEN="${TOKEN#bearer }"

ENDPOINT=https://parse.vyibc.com/api/parse
if [[ -n "$ENDPOINT_OVERRIDE" ]]; then
  ENDPOINT="$ENDPOINT_OVERRIDE"
fi

COMMON_HEADERS=()
if [[ -n "$TOKEN" ]]; then
  COMMON_HEADERS+=(-H "Authorization: Bearer $TOKEN")
fi

echo "Calling auto-parse..." >&2

case "$MODE" in
parse)
  # watermark 默认 false，支持 true/false 字符串
  WM="false"
  if [[ "${WATERMARK:-}" == "true" ]]; then WM="true"; fi

  PAYLOAD=$(python3 -c "
import json, sys
data = {
  'url': sys.argv[1],
  'watermark': sys.argv[2] == 'true',
  'export': {'provider': 'r2'}
}
print(json.dumps(data))
" "$URL" "$WM")

  RESP=$(curl --connect-timeout 15 --max-time 600 --fail-with-body -sS -L \
    "$ENDPOINT" ${COMMON_HEADERS[@]+"${COMMON_HEADERS[@]}"} \
    -H "Content-Type: application/json" -d "$PAYLOAD")

  python3 -c "
import sys, json
data = sys.argv[1]
try:
    d = json.loads(data)
except Exception:
    print(data)
    sys.exit(0)
if 'error' in d:
    print('错误:', d['error'])
    sys.exit(1)
platform = d.get('platform', '')
wm = d.get('watermark', True)
wm_label = '有水印' if wm else '无水印'
print()
print('平台     :', platform)
print('视频ID   :', d.get('videoId', ''))
print('标题     :', d.get('title', '（无标题）'))
print('水印     :', wm_label)
print('R2地址   :', d.get('ossUrl', '（上传失败）'))
print('作者     :', d.get('author', ''))
print('时长     :', d.get('durationSec', d.get('duration', '')))
print('统计     :', json.dumps(d.get('statistics', {}), ensure_ascii=False))
if d.get('transcript'):
    print('文字稿   :', d['transcript'].get('status', 'available'))
if d.get('chunks'):
    print('切片数   :', len(d['chunks']))
print('原始地址 :', d.get('videoUrl', '')[:80] + '...')
print()
print(json.dumps(d, ensure_ascii=False, indent=2))
" "$RESP"
  ;;
  *)
    echo "Unsupported mode: $MODE" >&2
    exit 1
    ;;
esac
