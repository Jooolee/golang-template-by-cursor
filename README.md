# Go Template Project

这是一个完整的 Golang 项目模板，包含了现代 Go 应用程序的标准结构和最佳实践。

## 项目结构

```
.
├── cmd/                    # 应用程序入口点
│   └── server/
│       └── main.go        # 服务器主程序
├── internal/              # 私有应用程序代码
│   ├── handlers/          # HTTP 处理器
│   │   └── user_handler.go
│   └── middleware/        # HTTP 中间件
│       └── middleware.go
├── pkg/                   # 公共库代码
│   ├── config/           # 配置管理
│   │   └── config.go
│   ├── logger/           # 日志工具
│   │   └── logger.go
│   └── models/           # 数据模型
│       └── models.go
├── scripts/              # 构建和部署脚本
│   └── migrate.go
├── main.go               # 简单示例程序
├── go.mod                # Go 模块文件
├── config.example.json   # 配置文件示例
├── Makefile              # Linux/Mac 自动化脚本
├── scripts.ps1           # Windows PowerShell 自动化脚本
├── run.bat               # Windows 批处理文件（推荐）
└── README.md             # 项目文档
```

## 功能特性

- ✅ HTTP 服务器 (使用 Gin 框架)
- ✅ 配置管理 (环境变量)
- ✅ 日志记录
- ✅ 中间件支持 (CORS, 日志, 请求ID, 限流)
- ✅ RESTful API 示例
- ✅ 数据模型定义
- ✅ 错误处理
- ✅ 项目结构最佳实践
- ✅ JSON 绑定和验证
- ✅ 路由分组管理
- ✅ **数据库模型自动生成** (使用 sqlc)
- ✅ **数据库迁移管理** (使用 golang-migrate)
- ✅ **PostgreSQL 支持** (使用 pgx)
- ✅ **Makefile 自动化脚本** (Linux/Mac)
- ✅ **PowerShell 自动化脚本** (Windows)

## 快速开始

### Windows 用户

#### 1. 安装依赖和工具

```powershell
# 方法 1：使用批处理文件（推荐）
run.bat deps
run.bat install-tools

# 方法 2：使用 PowerShell 脚本
powershell -ExecutionPolicy Bypass -File scripts.ps1 deps
powershell -ExecutionPolicy Bypass -File scripts.ps1 install-tools
```

#### 2. 数据库设置

```powershell
# 方法 1：使用批处理文件（推荐）
run.bat db-create
run.bat migrate-up

# 方法 2：使用 PowerShell 脚本
powershell -ExecutionPolicy Bypass -File scripts.ps1 db-create
powershell -ExecutionPolicy Bypass -File scripts.ps1 migrate-up

# 或者使用 setup 命令
go run cmd/setup/main.go
```

#### 3. 生成数据库模型

```powershell
# 方法 1：使用批处理文件（推荐）
run.bat generate-models

# 方法 2：使用 PowerShell 脚本
powershell -ExecutionPolicy Bypass -File scripts.ps1 generate-models
```

#### 4. 运行应用程序

```powershell
# 运行简单示例
go run main.go

# 运行完整服务器
go run cmd/server/main.go

# 方法 1：使用批处理文件（推荐）
run.bat run
run.bat run-dev

# 方法 2：使用 PowerShell 脚本
powershell -ExecutionPolicy Bypass -File scripts.ps1 run
powershell -ExecutionPolicy Bypass -File scripts.ps1 run-dev
```

### Linux/Mac 用户

#### 1. 安装依赖和工具

```bash
# 安装 Go 依赖
make deps

# 安装开发工具 (sqlc, migrate, golangci-lint)
make install-tools
```

#### 2. 数据库设置

```bash
# 创建数据库 (需要先安装 PostgreSQL)
make db-create

# 运行数据库迁移
make migrate-up

# 或者使用 setup 命令
go run cmd/setup/main.go
```

#### 3. 生成数据库模型

```bash
# 从 SQL 文件生成 Go 模型
make generate-models
```

#### 4. 运行应用程序

```bash
# 运行简单示例
go run main.go

# 运行完整服务器
go run cmd/server/main.go

# 或使用 Makefile
make run
```

## 环境变量配置

复制配置文件示例并修改：

```bash
cp config.example.json config.json
```

或者设置环境变量：

```bash
export SERVER_HOST=localhost
export SERVER_PORT=8080
export DB_HOST=localhost
export DB_PORT=5432
export LOG_LEVEL=info
```

## API 端点

| 方法 | 端点 | 描述 |
|------|------|------|
| GET | `/health` | 健康检查 |
| GET | `/api/v1/users` | 获取用户列表 |
| GET | `/api/v1/users/{id}` | 获取单个用户 |
| POST | `/api/v1/users` | 创建用户 |
| PUT | `/api/v1/users/{id}` | 更新用户 |
| DELETE | `/api/v1/users/{id}` | 删除用户 |

## 开发指南

### 添加新的处理器

1. 在 `internal/handlers/` 目录下创建新的处理器文件
2. 实现 HTTP 处理方法
3. 在 `cmd/server/main.go` 中注册路由

### 添加新的中间件

1. 在 `internal/middleware/` 目录下添加中间件
2. 在 `cmd/server/main.go` 中注册中间件

### 添加新的数据模型

1. 在 `pkg/models/models.go` 中添加结构体定义
2. 添加相应的验证标签

## 构建和部署

### 构建二进制文件

```bash
go build -o bin/server cmd/server/main.go
```

### Docker 构建

```dockerfile
FROM golang:1.21-alpine AS builder
WORKDIR /app
COPY . .
RUN go mod download
RUN go build -o server cmd/server/main.go

FROM alpine:latest
RUN apk --no-cache add ca-certificates
WORKDIR /root/
COPY --from=builder /app/server .
CMD ["./server"]
```

## 命令参考

### Windows PowerShell 命令

#### 开发命令
```powershell
powershell -ExecutionPolicy Bypass -File scripts.ps1 help              # 显示所有可用命令
powershell -ExecutionPolicy Bypass -File scripts.ps1 deps              # 安装 Go 依赖
powershell -ExecutionPolicy Bypass -File scripts.ps1 install-tools     # 安装开发工具
powershell -ExecutionPolicy Bypass -File scripts.ps1 build             # 构建应用程序
powershell -ExecutionPolicy Bypass -File scripts.ps1 run               # 运行应用程序
powershell -ExecutionPolicy Bypass -File scripts.ps1 run-dev            # 开发模式运行
powershell -ExecutionPolicy Bypass -File scripts.ps1 test               # 运行测试
powershell -ExecutionPolicy Bypass -File scripts.ps1 test-coverage      # 运行测试并生成覆盖率报告
powershell -ExecutionPolicy Bypass -File scripts.ps1 lint              # 代码检查
powershell -ExecutionPolicy Bypass -File scripts.ps1 fmt               # 格式化代码
powershell -ExecutionPolicy Bypass -File scripts.ps1 clean             # 清理构建文件
```

#### 数据库命令
```powershell
powershell -ExecutionPolicy Bypass -File scripts.ps1 db-create         # 创建数据库
powershell -ExecutionPolicy Bypass -File scripts.ps1 db-drop           # 删除数据库
powershell -ExecutionPolicy Bypass -File scripts.ps1 migrate-up        # 运行数据库迁移
powershell -ExecutionPolicy Bypass -File scripts.ps1 migrate-down       # 回滚数据库迁移
powershell -ExecutionPolicy Bypass -File scripts.ps1 migrate-status     # 查看迁移状态
powershell -ExecutionPolicy Bypass -File scripts.ps1 generate-models  # 从 SQL 生成 Go 模型
```

#### Docker 命令
```powershell
powershell -ExecutionPolicy Bypass -File scripts.ps1 docker-build      # 构建 Docker 镜像
powershell -ExecutionPolicy Bypass -File scripts.ps1 docker-run        # 运行 Docker 容器
powershell -ExecutionPolicy Bypass -File scripts.ps1 docker-stop       # 停止 Docker 容器
```

### Linux/Mac Makefile 命令

#### 开发命令
```bash
make help              # 显示所有可用命令
make deps              # 安装 Go 依赖
make install-tools     # 安装开发工具
make build             # 构建应用程序
make run               # 运行应用程序
make run-dev           # 开发模式运行
make test              # 运行测试
make test-coverage     # 运行测试并生成覆盖率报告
make lint              # 代码检查
make fmt               # 格式化代码
make clean             # 清理构建文件
```

#### 数据库命令
```bash
make db-create         # 创建数据库
make db-drop           # 删除数据库
make migrate-up        # 运行数据库迁移
make migrate-down       # 回滚数据库迁移
make migrate-status     # 查看迁移状态
make generate-models    # 从 SQL 生成 Go 模型
make schema-dump       # 导出数据库结构
make schema-load        # 导入数据库结构
```

#### Docker 命令
```bash
make docker-build      # 构建 Docker 镜像
make docker-run        # 运行 Docker 容器
make docker-stop       # 停止 Docker 容器
```

## 数据库模型生成

### 使用 sqlc 生成模型

1. **编写 SQL 查询**：在 `sql/queries/` 目录下创建 `.sql` 文件
2. **定义数据库结构**：在 `sql/schema/` 目录下创建 `.sql` 文件
3. **生成 Go 代码**：
   - **Windows**: `powershell -ExecutionPolicy Bypass -File scripts.ps1 generate-models`
   - **Linux/Mac**: `make generate-models`

### 示例 SQL 查询

```sql
-- sql/queries/users.sql
-- name: CreateUser :one
INSERT INTO users (username, email, password_hash) 
VALUES ($1, $2, $3) RETURNING *;

-- name: GetUser :one
SELECT * FROM users WHERE id = $1 LIMIT 1;

-- name: ListUsers :many
SELECT * FROM users ORDER BY created_at DESC LIMIT $1 OFFSET $2;
```

### 生成的 Go 代码

sqlc 会自动生成：
- 结构体定义
- 查询方法
- 参数绑定
- 类型安全的接口

## 数据库迁移

### 创建新迁移

**Windows**:
```powershell
# 使用 PowerShell 脚本创建迁移
powershell -ExecutionPolicy Bypass -File scripts.ps1 migration-create
# 输入迁移名称，例如：add_user_table
```

**Linux/Mac**:
```bash
make migration-create
# 输入迁移名称，例如：add_user_table
```

### 迁移文件结构

```
migrations/
├── 20231201000001_add_user_table.up.sql
├── 20231201000001_add_user_table.down.sql
├── 20231201000002_add_posts_table.up.sql
└── 20231201000002_add_posts_table.down.sql
```

## Windows 用户特别说明

### PowerShell 执行策略

Windows 默认的 PowerShell 执行策略可能阻止脚本运行。如果遇到执行策略错误，可以使用以下方法：

#### 方法 1：临时绕过执行策略（推荐）
```powershell
powershell -ExecutionPolicy Bypass -File scripts.ps1 [command]
```

#### 方法 2：设置执行策略
```powershell
# 以管理员身份运行 PowerShell
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
```

#### 方法 3：使用批处理文件（推荐）
项目已包含 `run.bat` 文件，可以直接使用：
```cmd
run.bat help
run.bat deps
run.bat run
run.bat generate-models
```

批处理文件会自动处理 PowerShell 执行策略问题，使用更加简单。

### Windows 开发环境

1. **安装 Go**: 从 [golang.org](https://golang.org/dl/) 下载并安装
2. **安装 PostgreSQL**: 从 [postgresql.org](https://www.postgresql.org/download/windows/) 下载并安装
3. **安装 Git**: 从 [git-scm.com](https://git-scm.com/download/win) 下载并安装
4. **可选工具**:
   - [Windows Terminal](https://github.com/microsoft/terminal) - 更好的终端体验
   - [VS Code](https://code.visualstudio.com/) - 推荐的代码编辑器

## 依赖项

- [Gin](https://github.com/gin-gonic/gin) - 高性能 HTTP Web 框架
- [sqlc](https://github.com/kyleconroy/sqlc) - SQL 编译器和代码生成器
- [golang-migrate](https://github.com/golang-migrate/migrate) - 数据库迁移工具
- [pgx](https://github.com/jackc/pgx) - PostgreSQL 驱动
- Go 1.23+

## 许可证

MIT License
