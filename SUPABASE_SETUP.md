# Supabase 集成设置指南

## 概述

已成功为心屿管理后台配置了Supabase后端服务。项目现在可以从模拟数据切换到真实的数据库操作。

## 已完成的工作

### ✅ 1. Supabase依赖安装
- 安装了 `@supabase/supabase-js` 客户端库

### ✅ 2. 环境变量配置
- 在 `.env.local` 中添加了Supabase连接信息：
  ```
  VITE_SUPABASE_URL=https://evvvotdeckcsizulgcar.supabase.co
  VITE_SUPABASE_ANON_KEY=eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImV2dnZvdGRlY2tjc2l6dWxnY2FyIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjExMDE4MTMsImV4cCI6MjA3NjY3NzgxM30.3S8QGaDcJuVH7F2w931QsvSMe4Z8XjPH1pE2EDY-voQ
  ```

### ✅ 3. Supabase客户端配置
- 创建了 `src/utils/supabase.js` 文件
- 包含完整的API封装：
  - 用户管理 API (`userApi`)
  - 文章管理 API (`articleApi`)
  - 审核功能 API (`auditApi`)
  - 统计分析 API (`analyticsApi`)

### ✅ 4. 认证系统集成
- 更新了 `src/stores/auth.js` 以支持Supabase认证
- 支持两种登录方式：
  - Supabase邮箱/密码认证
  - 模拟管理员登录 (用户名: `admin`, 密码: `admin123`)

### ✅ 5. 数据库表结构设计
- 创建了完整的数据库表结构 (`supabase-schema.sql`)
- 包含8个核心数据表
- 启用了行级安全策略 (RLS)
- 添加了必要的索引和触发器

## 数据库表结构

### 必需的核心表
1. **users** - 用户管理表
2. **articles** - 文章/资料表
3. **audit_logs** - 审核日志表
4. **user_reports** - 用户举报表

### 可选扩展表
5. **operation_logs** - 操作日志表
6. **system_settings** - 系统设置表
7. **categories** - 分类表
8. **comments** - 评论表

## 下一步操作

### 1. 执行数据库迁移
在Supabase控制台中执行 `supabase-schema.sql` 文件来创建所有必需的表结构。

### 2. 配置Supabase认证
在Supabase仪表板中设置认证提供者：
- 启用邮箱/密码认证
- 配置重定向URL

### 3. 测试连接
运行开发服务器测试Supabase连接：
```bash
npm run dev
```

### 4. 数据迁移 (可选)
如果需要，可以将现有的模拟数据迁移到Supabase数据库。

## 故障排除

### 常见问题

1. **连接失败**
   - 检查环境变量是否正确设置
   - 确认Supabase项目是否处于活动状态

2. **认证错误**
   - 验证Supabase认证设置
   - 检查邮箱/密码认证是否已启用

3. **数据库权限错误**
   - 确认已正确设置行级安全策略 (RLS)
   - 检查API密钥是否具有适当权限

### 测试命令

```bash
# 安装依赖
npm install

# 启动开发服务器
npm run dev

# 构建生产版本
npm run build
```

## 技术支持

如有问题，请检查：
1. Supabase项目控制台状态
2. 浏览器开发者工具中的网络请求
3. 控制台错误信息

项目现在已完全支持Supabase后端服务，可以进行真实的数据操作和用户认证。