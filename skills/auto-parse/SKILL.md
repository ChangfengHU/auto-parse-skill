---
name: auto-parse
description: "当用户说"解析抖音"、"解析小红书"、"去水印"、"下载视频"、"存到R2"，或粘贴含 v.douyin.com / xiaohongshu.com / xhslink.com 的链接或分享文本时自动触发。解析抖音、小红书视频链接，自动去水印并上传到 R2，返回永久可访问地址。"
---

# Auto Parse

## 作用

解析抖音、小红书视频链接，去水印后上传到 R2，返回永久地址。

- **抖音**：默认无水印（~25s，服务端有有效 Cookie）；传 `--watermark=true` 走快速有水印模式（~3s）
- **小红书**：固定无水印（~5s）
- **输入**：支持完整分享文本（含前后文字），自动提取链接

## 执行

```bash
~/.claude/skills/auto-parse/scripts/run.sh --mode=parse --url="<url或完整分享文本>" [--watermark=false]
```

## 参数

| 参数 | 必填 | 默认 | 说明 |
|------|------|------|------|
| `--mode` | 是 | — | 固定填 `parse` |
| `--url` | 是 | — | 抖音/小红书链接或完整分享文本 |
| `--watermark` | 否 | `false` | `false`=无水印（慢），`true`=有水印（快速，仅抖音） |

## 返回字段说明

| 字段 | 说明 |
|------|------|
| `ossUrl` | **R2 永久地址**，优先展示给用户 |
| `videoUrl` | 原始 CDN 地址（短效，备用） |
| `title` | 视频标题/文案 |
| `platform` | `douyin` / `xiaohongshu` |
| `watermark` | `false`=无水印，`true`=有水印 |
| `videoId` | 平台视频唯一 ID |

## 调用示例

### 抖音无水印（默认）
```bash
~/.claude/skills/auto-parse/scripts/run.sh --mode=parse \
  --url='6.94 L@W.zT 好时光都该被宝贝 https://v.douyin.com/nkmqUbpLnA0/ 复制此链接...'
```

### 抖音快速有水印（~3s）
```bash
~/.claude/skills/auto-parse/scripts/run.sh --mode=parse \
  --url='https://v.douyin.com/nkmqUbpLnA0/' --watermark=true
```

### 小红书
```bash
~/.claude/skills/auto-parse/scripts/run.sh --mode=parse \
  --url='https://www.xiaohongshu.com/explore/xxx'
```

## 错误处理

| 错误信息 | 处理方式 |
|---------|---------|
| Playwright 超时 | Cookie 可能过期，改用 `--watermark=true` 快速模式重试 |
| 未找到有效的抖音分享链接 | 请用户重新粘贴完整链接 |
| 暂不支持该平台 | 目前支持抖音、小红书 |
| 页面中未找到视频地址 | 视频可能已删除或需登录 |

## 直接执行（无需安装）

```bash
bash <(curl -fsSL https://skill.vyibc.com/auto-parse.sh) --mode=parse --url='https://v.douyin.com/nkmqUbpLnA0/'
```
