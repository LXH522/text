# Interest Community App

一个综合兴趣社区应用，用户可以创建和加入兴趣圈子，分享内容，进行社交互动。

## 功能特性

### 用户功能
- ✅ 用户注册和登录 (JWT认证)
- ✅ 个人资料管理
- ✅ 兴趣标签选择和管理

### 社区功能
- ✅ 创建和加入兴趣圈子
- ✅ 在圈子中发布帖子
- ✅ 评论和点赞帖子
- ✅ 浏览和发现新圈子

### 社交功能
- ✅ 用户间私信聊天
- ✅ 实时消息通知 (Socket.IO)
- ✅ 会话列表管理

## 技术栈

### 前端 (Flutter)
- **框架**: Flutter 3.0+
- **状态管理**: Riverpod
- **实时通信**: Socket.IO Client
- **HTTP客户端**: http package
- **路由**: 声明式路由

### 后端 (Node.js)
- **框架**: Express.js
- **数据库**: PostgreSQL
- **实时通信**: Socket.IO
- **认证**: JWT
- **密码加密**: bcryptjs

## 项目结构

```
interest_community_app/
├── frontend/                    # Flutter 前端项目
│   ├── lib/
│   │   ├── main.dart           # 应用入口
│   │   ├── app.dart            # 主应用组件
│   │   ├── models/              # 数据模型
│   │   ├── providers/           # Riverpod 状态管理
│   │   ├── screens/            # 页面组件
│   │   ├── services/           # API 和 Socket 服务
│   │   ├── utils/              # 工具函数和路由
│   │   └── widgets/            # 通用组件
│   ├── pubspec.yaml            # Flutter 依赖配置
│   └── analysis_options.yaml   # 代码分析配置
│
├── backend/                     # Node.js 后端项目
│   ├── src/
│   │   ├── server.js           # 服务器入口
│   │   ├── config/             # 配置文件
│   │   ├── controllers/         # 控制器
│   │   ├── routes/              # 路由定义
│   │   ├── middleware/          # 中间件
│   │   ├── models/              # 数据模型
│   │   ├── services/            # 业务逻辑服务
│   │   └── scripts/             # 脚本文件
│   ├── package.json            # Node.js 依赖配置
│   ├── .env                    # 环境变量配置
│   └── Dockerfile              # Docker 部署配置
│
├── docker-compose.yml          # Docker Compose 配置
└── README.md                   # 项目说明文档
```

## 快速开始

### 前置要求

- Node.js 18+
- Flutter SDK 3.0+
- PostgreSQL 15+
- Docker (可选，用于容器化部署)

### 方式一：本地开发

#### 1. 启动 PostgreSQL 数据库

```bash
# 使用 Docker 启动 PostgreSQL
docker run -d \
  --name interest_community_db \
  -e POSTGRES_DB=interest_community \
  -e POSTGRES_USER=postgres \
  -e POSTGRES_PASSWORD=postgres \
  -p 5432:5432 \
  postgres:15
```

#### 2. 配置后端

```bash
cd backend

# 安装依赖
npm install

# 配置环境变量
cp .env.example .env
# 编辑 .env 文件，配置数据库连接信息

# 初始化数据库表
node src/scripts/initDb.js

# 启动开发服务器
npm run dev
```

后端服务将在 http://localhost:3000 启动。

#### 3. 配置前端

```bash
cd frontend

# 获取 Flutter 依赖
flutter pub get

# 运行应用
flutter run
```

### 方式二：使用 Docker (推荐)

```bash
# 启动所有服务
docker-compose up -d

# 查看服务状态
docker-compose ps

# 查看日志
docker-compose logs -f
```

## API 端点

### 认证
- `POST /api/auth/register` - 用户注册
- `POST /api/auth/login` - 用户登录
- `GET /api/auth/verify` - 验证 Token

### 用户
- `GET /api/users/profile` - 获取个人资料
- `PUT /api/users/profile` - 更新个人资料
- `PUT /api/users/interests` - 更新兴趣标签
- `GET /api/users/:id` - 获取指定用户信息

### 圈子
- `POST /api/circles` - 创建圈子
- `GET /api/circles` - 获取所有圈子
- `GET /api/circles/:id` - 获取圈子详情
- `POST /api/circles/:id/join` - 加入圈子
- `POST /api/circles/:id/leave` - 离开圈子

### 帖子
- `POST /api/posts` - 创建帖子
- `GET /api/posts` - 获取所有帖子
- `DELETE /api/posts/:id` - 删除帖子
- `POST /api/posts/:id/like` - 点赞帖子
- `DELETE /api/posts/:id/like` - 取消点赞
- `GET /api/posts/:id/comments` - 获取评论
- `POST /api/posts/:id/comments` - 添加评论

### 私信
- `POST /api/messages` - 发送消息
- `GET /api/messages/conversations` - 获取会话列表
- `GET /api/messages/:userId` - 获取与指定用户的消息

## 实时功能

应用使用 Socket.IO 实现以下实时功能：

- 实时消息推送
- 用户在线状态
- 消息送达确认
- 输入状态提示

### Socket.IO 事件

**客户端发送：**
- `join_conversation` - 加入对话
- `leave_conversation` - 离开对话
- `send_message` - 发送消息
- `typing` - 输入状态

**服务端推送：**
- `new_message` - 新消息
- `user_typing` - 用户正在输入

## 数据模型

### Users (用户)
```sql
id, username, email, password, bio, avatar_url, created_at
```

### Tags (兴趣标签)
```sql
id, name, created_at
```

### User_Interests (用户兴趣关联)
```sql
id, user_id, tag_id
```

### Circles (圈子)
```sql
id, name, description, category, creator_id, created_at
```

### Circle_Members (圈子成员)
```sql
id, circle_id, user_id, role, joined_at
```

### Posts (帖子)
```sql
id, content, user_id, circle_id, created_at
```

### Likes (点赞)
```sql
id, post_id, user_id, created_at
```

### Comments (评论)
```sql
id, content, post_id, user_id, created_at
```

### Messages (私信)
```sql
id, sender_id, receiver_id, content, created_at
```

## 开发指南

### 添加新的 API 端点

1. 在 `src/routes/` 创建路由文件
2. 在 `src/controllers/` 创建控制器
3. 在 `src/server.js` 中注册路由

### 添加新的数据模型

1. 在 `frontend/lib/models/` 创建模型类
2. 在相应的 Provider 中实现 CRUD 操作

### 状态管理 (Riverpod)

使用 `StateNotifierProvider` 管理复杂状态：

```dart
final myProvider = StateNotifierProvider<MyNotifier, MyState>((ref) {
  return MyNotifier();
});
```

## 环境变量

### 后端 (.env)
```env
PORT=3000
NODE_ENV=development
DB_HOST=localhost
DB_PORT=5432
DB_NAME=interest_community
DB_USER=postgres
DB_PASSWORD=postgres
JWT_SECRET=your-secret-key
JWT_EXPIRES_IN=7d
```

## 测试

### 运行后端测试
```bash
cd backend
npm test
```

### 运行前端测试
```bash
cd frontend
flutter test
```

## 部署

### Docker 部署

```bash
# 构建镜像
docker-compose build

# 启动服务
docker-compose up -d

# 停止服务
docker-compose down
```

### 生产环境

1. 修改 `.env` 中的 `JWT_SECRET`
2. 配置 HTTPS
3. 使用 PostgreSQL 生产实例
4. 启用防火墙规则

## 许可证

MIT License
