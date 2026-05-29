# Mattermost 正式部署包（預設繁體中文）

這是基於 [Mattermost Team Edition](https://github.com/mattermost/mattermost) 官方 Docker Image 的正式部署配置，**預設語言為繁體中文**。

---

## 特色

- ✅ **預設繁體中文** — 登入頁、註冊頁、管理後台全部中文
- ✅ **正式部署** — PostgreSQL + 持久化儲存 + 自動重啟
- ✅ **資料持久化** — 重啟/更新不會掉資料
- ✅ **健康檢查** — 自動監控服務狀態
- ✅ **安全性強化** — 權限限制、唯讀掛載

---

## 系統需求

| 項目 | 最低 | 建議 |
|------|:----:|:----:|
| CPU | 1 vCPU | 2 vCPU |
| RAM | 2 GB | 4 GB |
| 硬碟 | 20 GB | 50 GB+ |
| OS | Ubuntu 22.04+ / Debian 12+ / CentOS 8+ |

---

## 快速開始

### 1. 安裝 Docker + Docker Compose

```bash
# Ubuntu / Debian
sudo apt update
sudo apt install -y docker.io docker-compose-plugin
sudo systemctl enable docker
sudo systemctl start docker
sudo usermod -aG docker $USER
# 重新登入後生效
```

### 2. 下載部署包

```bash
git clone https://github.com/yourusername/mattermost-deploy.git
cd mattermost-deploy
```

或直接把這個資料夾上傳到 VPS。

### 3. 設定環境變數

```bash
cp env.example .env
nano .env
```

**務必修改以下項目：**

| 欄位 | 說明 | 範例 |
|------|------|------|
| `MM_SERVICESETTINGS_SITEURL` | 你的域名 | `https://chat.yourcompany.com` |
| `MM_SUPPORTSETTINGS_SUPPORTEMAIL` | 管理員信箱 | `admin@yourcompany.com` |
| `POSTGRES_PASSWORD` | 資料庫密碼 | 設一個強密碼 |
| `MM_TEAMSETTINGS_ENABLEOPENSERVER` | 開放註冊 | `false`（建議） |

### 4. 建立資料目錄

```bash
mkdir -p volumes/postgres/data volumes/postgres/run
mkdir -p volumes/mattermost/{config,data,logs,plugins,client-plugins,bleve-indexes}
```

### 5. 啟動 Mattermost

```bash
docker compose up -d
```

### 6. 初始化

等約 30-60 秒讓服務啟動，然後瀏覽器打開：

```
https://your-domain.com:8065
```

或（如果用 IP）：

```
http://your-server-ip:8065
```

1. 點「還沒有帳號？」建立第一個使用者
2. 這個使用者自動成為 **系統管理員**
3. 開始使用！介面已經是繁體中文

---

## 語言設定說明

`.env` 中已預設：

```bash
MM_LOCALIZATIONSETTINGS_DEFAULTSERVERLOCALE=zh-TW
MM_LOCALIZATIONSETTINGS_DEFAULTCLIENTLOCALE=zh-TW
MM_LOCALIZATIONSETTINGS_AVAILABLELOCALES=zh-TW
```

效果：
- 登入頁面 → 中文
- 註冊頁面 → 中文
- 系統控制台 → 中文
- 使用者無法切換到其他語言

如果想開放多語言，把 `AVAILABLELOCALES` 改成：
```bash
MM_LOCALIZATIONSETTINGS_AVAILABLELOCALES=zh-TW,en,ja
```

---

## 常用指令

```bash
# 查看狀態
docker compose ps

# 看日誌
docker compose logs -f mattermost

# 重啟
docker compose restart

# 更新版本
docker compose down
docker compose pull
docker compose up -d

# 備份資料庫
docker exec mattermost-postgres pg_dump -U mmuser mattermost > backup-$(date +%Y%m%d).sql

# 備份上傳檔案
rsync -av volumes/mattermost/data/ /backup/mattermost-data/
```

---

## HTTPS 設定（建議）

有兩種方式：

### 方式 A：Cloudflare Tunnel（最簡單）

參考 [Cloudflare Tunnel 設定指南](../line-works-alternatives/mattermost-setup-guide.md)，不需要自己管 SSL 憑證。

### 方式 B：Nginx + Let's Encrypt

```bash
# 安裝 certbot
sudo apt install -y certbot python3-certbot-nginx

# 取得憑證
sudo certbot certonly --standalone -d chat.yourcompany.com

# 設定 Nginx 反向代理（見 nginx/ 目錄範例）
```

---

## 備份策略

建議每天自動備份：

```bash
# 加到 crontab
crontab -e

# 每天凌晨 3 點備份
0 3 * * * cd /path/to/mattermost-deploy && docker exec mattermost-postgres pg_dump -U mmuser mattermost > /backup/mm-db-$(date +\%Y\%m\%d).sql
0 3 * * * rsync -av /path/to/mattermost-deploy/volumes/mattermost/data/ /backup/mm-files/
```

---

## 檔案結構

```
mattermost-deploy/
├── docker-compose.yml      # 主要部署配置
├── env.example             # 環境變數範本
├── README.md               # 本文件
└── volumes/                # 資料儲存（啟動後產生）
    ├── postgres/
    │   └── data/           # 資料庫檔案
    └── mattermost/
        ├── config/         # 設定檔
        ├── data/           # 上傳檔案
        ├── logs/           # 日誌
        ├── plugins/        # 外掛
        └── bleve-indexes/  # 搜尋索引
```

---

## 常見問題

**Q：第一次啟動要多久？**
> 約 30-60 秒，取決於 VPS 效能。

**Q：更新 Mattermost 版本會掉資料嗎？**
> 不會，資料都存在 `volumes/` 目錄中。更新前建議先備份。

**Q：可以改登入頁的 Logo 嗎？**
> 可以。進入 System Console → Site Configuration → Custom Branding，上傳你的 Logo。

**Q：SMTP 怎麼設定？**
> System Console → Environment → SMTP，填入你的郵件伺服器資訊。

---

## 原始碼

本部署包基於：
- [Mattermost Team Edition](https://github.com/mattermost/mattermost) — MIT License
- [PostgreSQL](https://www.postgresql.org/) — PostgreSQL License

---

## 授權

本部署配置文件採用 MIT License，可自由使用、修改、散佈。
