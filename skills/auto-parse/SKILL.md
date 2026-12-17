---
name: auto-parse
description: "当用户说"解析抖音"、"解析小红书"、"解析 YouTube"、"去水印"、"下载视频"、"存到R2"，或粘贴 Douyin/XHS/YouTube 链接时自动触发。统一调用既有 auto-parse 服务：解析元数据并返回 R2 下载地址；YouTube 由 vyibc-youtube MCP 使用 Vault 中的登录会话处理 SABR/403。"
---

# Auto Parse

## 作用

统一解析视频链接并返回 R2 下载地址。

- **YouTube**：返回标题、频道/作者、时长、播放/点赞/评论统计、字幕语种、可用 transcript，以及按 5 分钟切片的 R2 视频 URL；后端复用 `vyibc-youtube` MCP 的登录会话 cookies。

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
| `--url` | 是 | — | 抖音/小红书/YouTube 链接或完整分享文本 |
| `--watermark` | 否 | `false` | `false`=无水印（慢），`true`=有水印（快速，仅抖音） |

## 返回字段说明

| 字段 | 说明 |
|------|------|
| `ossUrl` | **R2 永久地址**，优先展示给用户 |
| `videoUrl` | 原始 CDN 地址（短效，备用） |
| `title` | 视频标题/文案 |
| `platform` | `douyin` / `xiaohongshu` / `youtube` |
| `watermark` | `false`=无水印，`true`=有水印 |
| `videoId` | 平台视频唯一 ID |
| `author` | 作者/频道 |
| `durationSec` | 视频时长（秒） |
| `statistics` | YouTube 播放/点赞/评论统计 |
| `transcript` | 官方字幕优先；否则为 Workers AI 转写结果/processing 状态 |
| `chunks` | YouTube 下载切片及其 R2 URL |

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

### YouTube

```bash
~/.claude/skills/auto-parse/scripts/run.sh --mode=parse --url='https://www.youtube.com/watch?v=XGa55NOqF7E'
```

YouTube 单次解析会等待元数据、低清视频切片和 transcript；十分钟左右的视频可能接近数分钟。private、age-gated、成员专享和部分直播视频仍取决于登录会话权限。

## 错误处理

| 错误信息 | 处理方式 |
|---------|---------|
| Playwright 超时 | Cookie 可能过期，改用 `--watermark=true` 快速模式重试 |
| 未找到有效的抖音分享链接 | 请用户重新粘贴完整链接 |
| 暂不支持该平台 | 目前支持抖音、小红书、YouTube |
| 页面中未找到视频地址 | 视频可能已删除或需登录 |

## 直接执行（无需安装）

```bash
bash <(curl -fsSL https://skill.vyibc.com/auto-parse.sh) --mode=parse --url='https://v.douyin.com/nkmqUbpLnA0/'
```
