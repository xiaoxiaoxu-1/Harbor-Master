# 审核功能完整实现指南

## 📋 概述

本文档说明了如何为心屿管理后台实现完整的内容审核功能，包括数据库字段扩展、前端功能实现和部署步骤。

## 🔧 数据库扩展

### 1. 执行SQL扩展脚本

在Supabase控制台中执行 `audit-extensions.sql` 文件，该脚本将：

#### 🏗️ 新增数据库表
- **reports** - 用户举报管理表
- **sensitive_words** - 敏感词管理表  
- **audit_records** - 审核操作记录表
- **notification_templates** - 通知模板表
- **backup_records** - 备份记录表

#### 📊 扩展现有表
- **treehole_posts** 表新增审核字段：
  - `audit_status` - 审核状态 (pending/approved/rejected)
  - `audit_time` - 审核时间
  - `auditor_id` - 审核人ID
  - `audit_reason` - 审核原因

#### 🎯 创建视图
- **pending_reviews** - 待审核内容视图
- **report_statistics** - 举报统计视图

## 🚀 前端功能实现

### 1. 内容审核页面 (ContentReview.vue)

#### ✅ 已实现功能
- **待审核帖子**: 获取未审核的树洞帖子
- **审核操作**: 通过/拒绝功能，包含原因输入
- **已审核帖子**: 显示审核历史记录
- **用户举报**: 完整的举报处理流程
- **知识文章**: 文章审核功能
- **统计数据**: 实时更新的审核统计

#### 🔍 数据获取逻辑
```javascript
// 获取待审核帖子
const fetchPendingPosts = async () => {
  const { data } = await supabase
    .from('treehole_posts')
    .select('*')
    .or('audit_status.is.null,audit_status.eq.pending')
    .order('created_at', { ascending: false })
}

// 审核操作
const approvePost = async (postId) => {
  // 1. 更新帖子审核状态
  await supabase.from('treehole_posts').update({
    audit_status: 'approved',
    audit_time: new Date().toISOString(),
    auditor_id: currentAdminId
  })
  
  // 2. 创建审核记录
  await supabase.from('audit_records').insert({
    target_id: postId,
    target_type: 'post',
    action: 'approve',
    new_status: 'approved',
    admin_id: currentAdminId
  })
}
```

### 2. 系统设置页面 (SystemSettings.vue)

#### 🛡️ 权限管理
- 管理员列表展示和操作
- 角色分配（超级管理员、资料库管理员、数据分析员）

#### ⚙️ 系统参数配置
- 数值参数设置（最大用户数、发帖限制等）
- 功能开关控制（匿名发帖、AI伴侣、内容审核等）

#### 📧 通知模板管理
- 模板列表展示
- 模板创建和编辑
- 多种通知类型支持

#### 💾 数据备份恢复
- 备份设置配置
- 手动备份功能
- 备份历史管理

#### 🚫 敏感词管理
- 敏感词列表和分类
- 搜索和筛选功能
- 批量导入导出
- 多种敏感词类型支持

## 🛡️ 安全策略

### 1. 行级安全 (RLS)
所有新表都启用了RLS，确保：
- 只有管理员可以访问审核功能
- 数据隔离和权限控制
- 操作审计追踪

### 2. 审核记录
所有审核操作都会记录到 `audit_records` 表：
- 操作时间
- 操作人员
- 操作类型
- 操作原因

## 📈 性能优化

### 1. 数据库索引
为关键查询字段创建了索引：
- 审核状态索引
- 创建时间索引
- 目标ID索引

### 2. 视图优化
使用数据库视图简化复杂查询：
- 待审核内容视图
- 统计数据视图

## 🎨 用户体验

### 1. 响应式设计
- 适配各种屏幕尺寸
- 移动端友好

### 2. 交互优化
- 实时数据更新
- 操作确认对话框
- 加载状态指示

### 3. 错误处理
- 友好的错误提示
- 自动重试机制
- 优雅降级

## 🔄 部署步骤

### 1. 数据库部署
```bash
# 1. 在Supabase控制台执行audit-extensions.sql
# 2. 验证表结构创建成功
# 3. 检查RLS策略生效
```

### 2. 前端部署
```bash
# 1. 确保所有代码修改已提交
# 2. 重新构建应用
npm run build
# 3. 部署到生产环境
```

### 3. 功能验证
```bash
# 1. 测试审核功能流程
# 2. 验证权限控制
# 3. 检查统计数据准确性
```

## 📊 监控和维护

### 1. 关键指标
- 审核处理时间
- 举报处理率
- 敏感词过滤效果

### 2. 日志监控
- 审核操作日志
- 错误日志监控
- 性能指标追踪

### 3. 定期维护
- 敏感词库更新
- 备份数据清理
- 审核规则优化

## 🐛 常见问题解决

### 1. 权限问题
确保Supabase用户具有管理员权限：
```sql
UPDATE auth.users SET raw_user_meta_data = '{"role": "admin"}' 
WHERE email = 'admin@xinyu.com';
```

### 2. 数据同步问题
检查RLS策略是否正确配置，确保数据可访问。

### 3. 性能问题
监控数据库查询性能，必要时添加更多索引。

## 📚 扩展建议

### 1. AI辅助审核
- 集成内容识别API
- 智能敏感词检测
- 自动审核建议

### 2. 多级审核
- 审核流程配置
- 多人审核机制
- 审核委托功能

### 3. 数据分析
- 审核效率分析
- 内容质量评估
- 用户行为分析

## 📞 技术支持

如有问题，请检查：
1. Supabase控制台错误日志
2. 浏览器开发者工具
3. 应用程序日志

---

**注意**: 本实现基于现有的Vue 3 + Supabase架构，确保所有依赖版本兼容。