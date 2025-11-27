# 审核功能部署检查清单

## 🗄️ 数据库部署

### ✅ SQL脚本执行
- [ ] 执行 `audit-extensions.sql` 脚本
- [ ] 验证所有表创建成功
- [ ] 检查字段添加正确
- [ ] 确认索引创建完成

### ✅ 表结构验证
```sql
-- 检查新创建的表
SELECT table_name FROM information_schema.tables 
WHERE table_schema = 'public' 
AND table_name IN ('reports', 'sensitive_words', 'audit_records', 'notification_templates', 'backup_records');

-- 检查treehole_posts表的新字段
SELECT column_name, data_type FROM information_schema.columns 
WHERE table_name = 'treehole_posts' 
AND column_name IN ('audit_status', 'audit_time', 'auditor_id', 'audit_reason');
```

### ✅ RLS策略检查
```sql
-- 检查RLS策略
SELECT schemaname, tablename, policyname, permissive, roles, cmd, qual 
FROM pg_policies 
WHERE tablename IN ('reports', 'sensitive_words', 'audit_records', 'notification_templates', 'backup_records');
```

### ✅ 初始数据检查
```sql
-- 检查敏感词初始数据
SELECT COUNT(*) FROM sensitive_words WHERE is_active = true;

-- 检查通知模板初始数据
SELECT COUNT(*) FROM notification_templates WHERE is_active = true;
```

## 🚀 前端部署

### ✅ 文件更新检查
- [ ] `ContentReview.vue` - 内容审核功能
- [ ] `SystemSettings.vue` - 系统设置功能
- [ ] `supabase.js` - API工具函数
- [ ] 新增SQL文件和文档

### ✅ 依赖检查
```bash
# 检查package.json中的依赖
npm list --depth=0

# 检查是否有新增依赖需要安装
npm install
```

### ✅ 构建测试
```bash
# 开发环境测试
npm run dev

# 生产环境构建
npm run build
```

## 🔧 功能验证

### ✅ 内容审核页面
- [ ] 待审核帖子正确显示
- [ ] 审核通过功能正常
- [ ] 审核拒绝功能正常
- [ ] 已审核帖子显示
- [ ] 用户举报功能正常
- [ ] 知识文章审核正常
- [ ] 统计数据准确

### ✅ 系统设置页面
- [ ] 权限管理功能正常
- [ ] 系统参数配置正常
- [ ] 通知模板管理正常
- [ ] 数据备份功能正常
- [ ] 敏感词管理正常
- [ ] 标签页切换正常

### ✅ 数据库连接测试
```javascript
// 测试数据库连接
const { data, error } = await supabase
  .from('sensitive_words')
  .select('count')
  .single();
```

## 🛡️ 安全检查

### ✅ 权限验证
- [ ] 普通用户无法访问审核功能
- [ ] 管理员权限正确配置
- [ ] RLS策略生效
- [ ] API端点权限控制

### ✅ 数据安全
- [ ] 敏感数据加密
- [ ] 审计日志记录
- [ ] SQL注入防护
- [ ] XSS防护检查

## 📊 性能检查

### ✅ 查询性能
```sql
-- 检查慢查询
SELECT query, mean_time, calls 
FROM pg_stat_statements 
ORDER BY mean_time DESC 
LIMIT 10;

-- 检查索引使用情况
SELECT schemaname, tablename, indexname, idx_scan, idx_tup_read, idx_tup_fetch 
FROM pg_stat_user_indexes;
```

### ✅ 前端性能
- [ ] 页面加载时间 < 3秒
- [ ] API响应时间 < 1秒
- [ ] 内存使用正常
- [ ] 无内存泄漏

## 🔄 回滚计划

### ✅ 数据库回滚
```sql
-- 备份当前数据
CREATE TABLE backup_treehole_posts AS SELECT * FROM treehole_posts;

-- 如需回滚字段
ALTER TABLE treehole_posts DROP COLUMN IF EXISTS audit_status;
ALTER TABLE treehole_posts DROP COLUMN IF EXISTS audit_time;
ALTER TABLE treehole_posts DROP COLUMN IF EXISTS auditor_id;
ALTER TABLE treehole_posts DROP COLUMN IF EXISTS audit_reason;

-- 如需回滚表
DROP TABLE IF EXISTS reports;
DROP TABLE IF EXISTS sensitive_words;
DROP TABLE IF EXISTS audit_records;
DROP TABLE IF EXISTS notification_templates;
DROP TABLE IF EXISTS backup_records;
```

### ✅ 代码回滚
```bash
# Git回滚到部署前状态
git log --oneline -10
git revert <commit-hash>
git push origin main
```

## 📝 测试用例

### ✅ 功能测试
```javascript
// 测试审核功能
describe('Content Review', () => {
  test('should approve post correctly', async () => {
    // 测试审核通过功能
  })
  
  test('should reject post with reason', async () => {
    // 测试审核拒绝功能
  })
})
```

### ✅ 边界测试
- [ ] 大量数据测试
- [ ] 并发操作测试
- [ ] 网络异常测试
- [ ] 权限边界测试

## 📈 监控设置

### ✅ 监控指标
- [ ] 数据库连接数
- [ ] API响应时间
- [ ] 错误率统计
- [ ] 用户活跃度

### ✅ 告警配置
- [ ] 数据库连接失败告警
- [ ] API错误率过高告警
- [ ] 磁盘空间不足告警
- [ ] 内存使用过高告警

## 📚 文档更新

### ✅ 技术文档
- [ ] API文档更新
- [ ] 数据库文档更新
- [ ] 部署文档更新
- [ ] 故障处理文档

### ✅ 用户文档
- [ ] 功能使用说明
- [ ] 常见问题解答
- [ ] 操作指南更新
- [ ] 视频教程制作

## 🎯 验收标准

### ✅ 功能完整性
- [ ] 所有需求功能已实现
- [ ] 用户体验符合预期
- [ ] 性能指标达标
- [ ] 安全要求满足

### ✅ 质量标准
- [ ] 代码质量合格
- [ ] 测试覆盖率达标
- [ ] 文档完整准确
- [ ] 部署流程顺畅

---

## 📞 紧急联系人

- **技术负责人**: [姓名] - [电话]
- **数据库管理员**: [姓名] - [电话]  
- **运维负责人**: [姓名] - [电话]
- **产品负责人**: [姓名] - [电话]

## 🔄 部署时间表

| 时间 | 任务 | 负责人 | 状态 |
|------|------|--------|------|
| 09:00 | 数据库脚本执行 | DBA | |
| 10:00 | 前端代码部署 | 开发 | |
| 11:00 | 功能验证测试 | QA | |
| 12:00 | 性能测试 | 运维 | |
| 13:00 | 安全检查 | 安全 | |
| 14:00 | 生产发布 | 运维 | |
| 15:00 | 最终验收 | 产品 | |

---

**注意**: 请严格按照检查清单逐项验证，确保每个环节都符合要求后再进行下一步操作。