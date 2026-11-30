# 资源仓库 (Resource Depot)

一个前后端分离的资源聚合与网盘分享网站系统，包含前台展示（资源分类、标签筛选、搜索、详情、网盘链接获取、评论、独立单页等）与后台管理（仪表盘统计、资源管理、分类标签、广告卡片、友链、导航菜单、系统设置等）。

## 技术栈

- **前端 (`frontend/`)**：Vue 3 + Vite + Vue Router + Pinia + Element Plus + Tailwind CSS + Axios + `vue-markdown-it`
- **后端 (`server/`)**：Node.js + Express + `sql.js` (SQLite) + JWT (`jsonwebtoken`) + Multer

## 目录结构

```text
.
├── frontend/                 # Vue 3 前端项目
│   ├── src/
│   │   ├── api/              # 接口封装
│   │   ├── components/       # 公共组件
│   │   ├── router/           # 路由配置 (createWebHistory)
│   │   ├── stores/           # Pinia 状态管理
│   │   ├── utils/            # 网盘解析、激励广告等工具
│   │   └── views/            # 前台页面与后台管理页面 (views/admin/)
│   └── vite.config.js        # Vite 配置 (端口 5173，代理 /api 与 /uploads 到 3001)
├── server/                   # Express 后端服务
│   ├── data/                 # SQLite 数据库文件 (resource-depot.db)
│   ├── uploads/              # 上传的图片与静态文件
│   ├── db.js                 # 数据库初始化与查询封装
│   └── index.js              # 后端 API 入口 (默认端口 3001)
├── start.bat                 # Windows 一键启动脚本
└── 资源仓库网站PRD_V3.0.md   # 产品需求文档
```

## 快速开始（本地开发）

### 环境要求

- Node.js >= 18（自带 `npm`）

### 方式一：Windows 一键启动

直接双击根目录下的 `start.bat`，脚本会自动检测并安装前后端缺失的依赖，随后分别启动后端（`3001`）与前端（`5173`）服务，并自动在浏览器打开 `http://localhost:5173`。

### 方式二：手动启动

1. **启动后端服务**：

   ```bash
   cd server
   npm install
   npm start
   ```

   后端默认运行在 `http://localhost:3001`。

2. **启动前端服务**（新开一个终端）：

   ```bash
   cd frontend
   npm install
   npm run dev
   ```

   前端默认运行在 `http://localhost:5173`，访问该地址即可浏览网站。

## 后台管理

- **后台登录地址**：`/admin/login`（本地开发为 `http://localhost:5173/admin/login`）
- **初始管理员账号**（仅在全新初始化数据库时写入）：
  - 用户名：`admin`
  - 密码：`admin123`

> **安全提示**：上线前请务必登录后台修改默认管理员密码，并将 `server/index.js` 中的 `JWT_SECRET` 替换为自定义的随机密钥。

## 生产环境部署

生产环境推荐使用 **Nginx 托管前端静态产物并反向代理后端接口 + PM2 守护 Node 进程**。

### 1. 打包前端

```bash
cd frontend
npm install
npm run build
```

构建产物生成在 `frontend/dist/` 目录。

### 2. 启动后端（PM2）

```bash
cd server
npm install --omit=dev
pm2 start index.js --name resource-depot
pm2 save
```

> 确保运行服务的用户对 `server/data/` 和 `server/uploads/` 具有读写权限。

### 3. Nginx 配置示例

```nginx
server {
    listen 80;
    server_name your-domain.com;

    client_max_body_size 20M;

    root /var/www/resource-depot/frontend/dist;
    index index.html;

    # 支持 Vue Router createWebHistory
    location / {
        try_files $uri $uri/ /index.html;
    }

    # 代理后端 API
    location /api/ {
        proxy_pass http://127.0.0.1:3001;
        proxy_http_version 1.1;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }

    # 代理上传的静态资源
    location /uploads/ {
        proxy_pass http://127.0.0.1:3001;
        proxy_set_header Host $host;
    }
}
```

## 数据备份

项目持久化数据全部存储在以下两个位置，迁移或备份时请注意保留：
- 数据库文件：`server/data/resource-depot.db`
- 上传文件目录：`server/uploads/`
