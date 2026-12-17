# auto-parse

解析抖音、小红书、YouTube 视频链接并返回 R2 地址；YouTube 元数据、字幕/转写和下载复用现有 `vyibc-youtube` MCP。支持完整分享文本输入（含前后文字），自动提取链接。

---

## 1. 直接执行 CLI

不需要安装 skill，一条命令直接调用：

```bash
bash <(curl -fsSL https://skill.vyibc.com/auto-parse.sh) --mode=parse --url='https://v.douyin.com/nkmqUbpLnA0/' --watermark=false
```

---

## 2. 安装为 Claude Code Skill

```bash
bash <(curl -fsSL 'https://skill.vyibc.com/install-auto-parse.sh')
```

安装后 skill 会写入：

- `~/.claude/skills/auto-parse/SKILL.md`
- `~/.claude/skills/auto-parse/scripts/run.sh`

### 安装完成后如何使用

对 Claude 说以下任意一句，skill 会自动触发：

- `解析抖音`
- `解析小红书`
- `去水印`
- `下载视频`
- `存到R2`
- `v.douyin.com`
- `xiaohongshu.com`
- `xhslink.com`
- `youtube.com/watch?v=...` / `youtu.be/...`

---

## 3. 支持的调用模式

| 模式 | 说明 |
|------|------|
| `parse` | 解析抖音、小红书或 YouTube 链接并返回 R2 地址。YouTube 额外返回标题、作者、时长、统计、字幕/转写和切片 URL；十分钟视频可能接近数分钟。 |

---

## 4. 调用示例

### 抖音无水印解析

```bash
bash <(curl -fsSL https://skill.vyibc.com/auto-parse.sh) --mode=parse --url='https://v.douyin.com/nkmqUbpLnA0/' --watermark=false
```

### 抖音快速有水印

```bash
bash <(curl -fsSL https://skill.vyibc.com/auto-parse.sh) --mode=parse --url='https://v.douyin.com/nkmqUbpLnA0/' --watermark=true
```

### 小红书解析

```bash
bash <(curl -fsSL https://skill.vyibc.com/auto-parse.sh) --mode=parse --url='https://www.xiaohongshu.com/explore/xxx'
```

---

## 5. 发布

本地发布（需在仓库目录下）：

```bash
./scripts/publish-skill.sh
```

从 GitHub `main` 远程发布：

```bash
bash <(curl -fsSL https://skill.vyibc.com/publish-auto-parse.sh)
```

---

## 6. 仓库结构

```text
README.md
scripts/
  auto-parse.sh                    # CLI 直接执行入口
  publish-auto-parse.sh             # 远程一键发布
  publish-skill.sh             # 本地发布
  upload-file.sh               # R2 上传工具
skills/
  auto-parse/
    SKILL.md                   # Claude Code skill 定义
    scripts/run.sh             # 唯一核心执行逻辑
```

`scripts/auto-parse.sh` 和安装后的 `skills/auto-parse/scripts/run.sh` 来自同一份脚本。

### YouTube

```bash
bash <(curl -fsSL https://skill.vyibc.com/auto-parse.sh) --mode=parse --url='https://www.youtube.com/watch?v=XGa55NOqF7E'
```
