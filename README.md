# 心屿管理后台

基于 Vue 3 + Element Plus + Tailwind CSS 构建的现代化管理后台系统。

## 功能特性

- 🎨 **现代化界面**: 基于 Element Plus 和 Tailwind CSS 的现代化设计
- 📱 **响应式布局**: 完美适配桌面端和移动端
- 🔐 **权限管理**: 完整的登录认证和路由守卫
- 📊 **数据可视化**: 集成 Chart.js 提供丰富的数据图表
- 🚀 **高性能**: 基于 Vite 构建，开发体验极佳

## 页面模块

- **登录页**: 用户登录认证
- **仪表盘**: 核心数据指标和图表展示
- **用户管理**: 用户信息管理和权限分配
- **内容审核**: 帖子内容审核管理
- **数据分析**: 数据统计和分析图表
- **系统设置**: 系统参数配置
- **操作日志**: 系统操作记录查询
- **个人中心**: 用户个人信息管理

## 技术栈

- **前端框架**: Vue 3
- **构建工具**: Vite
- **UI组件库**: Element Plus
- **样式框架**: Tailwind CSS
- **路由管理**: Vue Router
- **状态管理**: Pinia
- **图表库**: Chart.js
- **图标库**: Font Awesome

## 项目结构

```
src/
├── components/     # 公共组件
│   ├── Layout.vue         # 主布局组件
│   └── CommonTable.vue    # 通用表格组件
├── router/        # 路由配置
│   └── index.js
├── stores/        # 状态管理
│   └── auth.js           # 用户认证状态
├── utils/         # 工具函数
│   ├── request.js        # HTTP请求工具
│   └── constants.js      # 常量定义
├── views/         # 页面组件
│   ├── Login.vue          # 登录页
│   ├── Dashboard.vue     # 仪表盘
│   ├── UserManagement.vue # 用户管理
│   ├── ContentReview.vue  # 内容审核
│   ├── DataAnalytics.vue  # 数据分析
│   ├── SystemSettings.vue # 系统设置
│   ├── OperationLog.vue  # 操作日志
│   └── PersonalCenter.vue # 个人中心
├── App.vue        # 根组件
├── main.js        # 入口文件
└── style.css      # 全局样式
```

## 快速开始

### 环境要求

- Node.js >= 16.0.0
- npm >= 7.0.0

### 1. 安装依赖

```bash
npm install
```

### 2. 开发模式

```bash
npm run dev
```

项目将在 http://localhost:5173 启动

### 3. 生产构建

```bash
npm run build
```

### 4. 预览构建结果

```bash
npm run preview
```

### 5. 检查代码质量

```bash
# 检查代码格式
npm run lint

# 自动修复代码格式问题
npm run lint:fix
```

## 默认账户

- 用户名：admin
- 密码：admin

登录后可访问所有管理功能。

## 开发指南

### 添加新页面

1. 在 `src/views/` 目录下创建新的 Vue 组件
2. 在 `src/router/index.js` 中添加路由配置
3. 如果需要权限控制，设置 `meta.requiresAuth: true`

### 使用通用表格组件

```vue
<template>
  <CommonTable
    title="用户列表"
    :tableData="userList"
    :columns="columns"
    :loading="loading"
    @page-change="handlePageChange"
    @size-change="handleSizeChange"
  >
    <template #actions>
      <el-button type="primary" @click="handleAdd">添加用户</el-button>
    </template>
    
    <template #actions="{ row }">
      <el-button size="small" @click="handleEdit(row)">编辑</el-button>
      <el-button size="small" type="danger" @click="handleDelete(row)">删除</el-button>
    </template>
  </CommonTable>
</template>
```

### 状态管理

使用 Pinia 进行状态管理，已配置用户认证状态：

```javascript
import { useAuthStore } from '@/stores/auth'

const authStore = useAuthStore()
// 登录
authStore.login(username, password)
// 登出
authStore.logout()
// 检查登录状态
authStore.isAuthenticated
```

## 部署说明

### 构建生产版本

```bash
npm run build
```

构建产物将生成在 `dist/` 目录下。

### 环境变量配置

创建 `.env.local` 文件配置环境变量：

```
VITE_APP_TITLE=心屿管理后台
VITE_API_BASE_URL=你的API地址
```

## 浏览器支持

- Chrome >= 88
- Firefox >= 78
- Safari >= 14
- Edge >= 88

## 许可证

MIT License