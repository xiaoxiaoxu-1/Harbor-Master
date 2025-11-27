# 内容审核功能设置指南

## 当前状态

目前内容审核页面已经修复了所有数据库相关的404和400错误，可以正常使用，但功能仅限于前端展示和本地状态管理。

## 问题描述

1. **404错误**: 尝试访问不存在的表 (`reports`, `post_audits`)
2. **400错误**: 尝试更新不存在的字段 (`status`, `audit_status`, `audit_time`)

## 解决方案

### 选项1: 仅使用前端功能 (推荐)

当前系统已经可以正常使用审核功能：
- ✅ 查看待审核帖子
- ✅ 通过/拒绝审核 (仅更新前端显示)
- ✅ 查看已审核帖子
- ✅ 审核统计
- ✅ 知识文章审核

这种方式的优点是无需修改数据库结构，适合演示和开发环境。

### 选项2: 完整的数据库集成

如果需要持久化审核状态，需要执行以下步骤：

#### 步骤1: 添加审核字段到treehole_posts表

```sql
-- 为treehole_posts表添加审核相关字段
ALTER TABLE treehole_posts 
ADD COLUMN IF NOT EXISTS status TEXT CHECK (status IN ('pending', 'approved', 'rejected', 'flagged')) DEFAULT 'pending',
ADD COLUMN IF NOT EXISTS audit_status TEXT CHECK (audit_status IN ('pending', 'approved', 'rejected', 'flagged')) DEFAULT 'pending',
ADD COLUMN IF NOT EXISTS audit_time TIMESTAMP WITH TIME ZONE,
ADD COLUMN IF NOT EXISTS auditor_id UUID REFERENCES auth.users(id) ON DELETE SET NULL;

-- 创建索引
CREATE INDEX IF NOT EXISTS idx_treehole_posts_status ON treehole_posts(status);
CREATE INDEX IF NOT EXISTS idx_treehole_posts_audit_status ON treehole_posts(audit_status);
```

#### 步骤2: 启用代码中的数据库更新

在`ContentReview.vue`中，将以下代码取消注释：

```javascript
// 在approvePost函数中
const { error: updateError } = await supabase
  .from('treehole_posts')
  .update({
    status: 'approved',
    audit_status: 'approved',
    audit_time: new Date().toISOString()
  })
  .eq('id', postId)

// 在rejectPost函数中
const { error: updateError } = await supabase
  .from('treehole_posts')
  .update({
    status: 'rejected',
    audit_status: 'rejected',
    audit_time: new Date().toISOString()
  })
  .eq('id', postId)
```

#### 步骤3: 创建完整的审核系统

执行`audit-tables.sql`文件来创建完整的审核相关表：
- `reports` - 用户举报表
- `post_audits` - 审核记录表

### 选项3: 混合方案

仅添加审核字段到treehole_posts表，不创建额外的表。这样可以：
- ✅ 持久化审核状态
- ✅ 避免复杂的多表关联
- ✅ 保持系统简洁

## 当前功能测试

可以测试以下功能：

1. **访问内容审核页面**: ✅ 正常
2. **查看待审核帖子**: ✅ 正常
3. **通过审核**: ✅ 正常 (本地状态)
4. **拒绝审核**: ✅ 正常 (本地状态)
5. **查看已审核**: ✅ 正常
6. **知识文章审核**: ✅ 正常
7. **统计数据**: ✅ 正常

## 建议的下一步

1. **开发环境**: 使用当前的前端功能即可
2. **生产环境**: 建议执行选项3，添加审核字段到treehole_posts表
3. **完整系统**: 如需要详细的举报和审核记录，执行选项2

## 注意事项

- 当前系统的审核操作不会持久化到数据库
- 页面刷新后，审核状态会重置
- 知识文章的审核状态可以正常持久化（因为is_published字段存在）
- 统计数据基于实时的数据库查询，所以数量是准确的

## 错误日志解释

- `Immersion Translate ERROR`: 浏览器插件错误，不影响系统功能
- `400 Bad Request`: 尝试更新不存在的字段，已修复
- `404 Not Found`: 尝试访问不存在的表，已修复