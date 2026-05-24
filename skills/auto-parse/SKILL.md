---
name: auto-parse
description: "当用户说"解析抖音"、"解析小红书"、"去水印"、"下载视频"、"存到R2"、"v.douyin.com"、"xiaohongshu.com"、"xhslink.com" 时自动触发。解析抖音、小红书视频链接，自动去水印并上传到 R2，返回永久可访问地址。支持完整分享文本输入（含前后文字），自动提取链接。"
---

# Auto Parse

## 作用

解析抖音、小红书视频链接，自动去水印并上传到 R2，返回永久可访问地址。支持完整分享文本输入（含前后文字），自动提取链接。

## 执行

```bash
~/.claude/skills/auto-parse/scripts/run.sh --mode=parse --url="<url>" --watermark="<watermark>"
```

## 参数

| 参数 | 必填 | 说明 |
|------|------|------|
| `--mode` | 是 | 调用模式，可选值：`parse` |
| `--url` | 否 | 解析抖音或小红书链接，去水印上传 R2。抖音默认无水印（~25s，需服务端有效 Cookie），传 watermark=true 走快速有水印模式（~3s）。小红书固定无水印（~5s）。 |
| `--watermark` | 否 | 解析抖音或小红书链接，去水印上传 R2。抖音默认无水印（~25s，需服务端有效 Cookie），传 watermark=true 走快速有水印模式（~3s）。小红书固定无水印（~5s）。 |

## 直接执行

```bash
bash <(curl -fsSL https://skill.vyibc.com/auto-parse.sh) --mode=parse --url='https://v.douyin.com/nkmqUbpLnA0/' --watermark=false
```

